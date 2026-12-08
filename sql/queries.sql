-- Amazon Prime CartSense: commented SQLite analysis queries
-- Dataset: simulated Amazon-style sessions; one row per session.
-- Value metrics exclude Value_Flag='Outlier' and Value_missing=1.
-- Duration averages exclude Duration_Flag='Outlier'; SQLite AVG ignores NULLs.

-- 1. Data validation: row count, unique sessions, missing-value flags
SELECT COUNT(*) AS total_sessions,
       COUNT(DISTINCT Session_ID) AS unique_sessions,
       SUM(Value_missing) AS missing_cart_value_sessions,
       SUM(Negative_Value_Flag) AS negative_value_sessions,
       SUM(CASE WHEN Value_Flag='Outlier' THEN 1 ELSE 0 END) AS value_outliers,
       SUM(CASE WHEN Duration_Flag='Outlier' THEN 1 ELSE 0 END) AS duration_outliers
FROM cart_sessions;

-- 2. Headline KPIs
SELECT
  ROUND(100.0 * SUM(CASE WHEN Drop_off_Stage='Success' THEN 1 ELSE 0 END) / COUNT(*), 2) AS overall_conversion_rate_pct,
  ROUND(100.0 * SUM(Is_Abandoned) / NULLIF(SUM(Is_Cart_Session),0), 2) AS cart_abandonment_rate_pct,
  ROUND(SUM(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN Total_Cart_Value ELSE 0 END), 2) AS revenue_at_risk,
  ROUND(AVG(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN Total_Cart_Value END), 2) AS average_abandoned_cart_value
FROM cart_sessions;

-- 3. Funnel drop-off: sessions ending at each stage / sessions that reached that stage
WITH stages(stage_order, stage_name) AS (
  VALUES (1,'Homepage'),(2,'Product Page'),(3,'Cart'),(4,'Checkout'),(5,'Payment'),(6,'Success')
)
SELECT s.stage_name,
       SUM(CASE WHEN c.Stage_Order=s.stage_order THEN 1 ELSE 0 END) AS sessions_ending_here,
       SUM(CASE WHEN c.Stage_Order>=s.stage_order THEN 1 ELSE 0 END) AS sessions_reaching_stage,
       ROUND(100.0 * SUM(CASE WHEN c.Stage_Order=s.stage_order THEN 1 ELSE 0 END) /
         NULLIF(SUM(CASE WHEN c.Stage_Order>=s.stage_order THEN 1 ELSE 0 END),0),2) AS stage_exit_rate_pct
FROM stages s CROSS JOIN cart_sessions c
GROUP BY s.stage_order,s.stage_name ORDER BY s.stage_order;

-- 4. Checkout and payment abandonment among sessions that reached Checkout
SELECT COUNT(*) AS sessions_reaching_checkout,
       SUM(CASE WHEN Drop_off_Stage IN ('Checkout','Payment') THEN 1 ELSE 0 END) AS sessions_ending_checkout_or_payment,
       ROUND(100.0 * SUM(CASE WHEN Drop_off_Stage IN ('Checkout','Payment') THEN 1 ELSE 0 END) /
         NULLIF(COUNT(*),0),2) AS checkout_payment_abandonment_pct
FROM cart_sessions WHERE Stage_Order>=4;

-- 5. Prime vs Non-Prime cart abandonment comparison
SELECT Prime_Member_Status,
       SUM(Is_Cart_Session) AS cart_sessions,
       SUM(Is_Abandoned) AS abandoned_cart_sessions,
       ROUND(100.0 * SUM(Is_Abandoned) / NULLIF(SUM(Is_Cart_Session),0),2) AS abandonment_rate_pct
FROM cart_sessions GROUP BY Prime_Member_Status ORDER BY Prime_Member_Status;

-- 6. Abandonment by device type
SELECT Device_Type, SUM(Is_Cart_Session) AS cart_sessions,
       SUM(Is_Abandoned) AS abandoned_cart_sessions,
       ROUND(100.0 * SUM(Is_Abandoned) / NULLIF(SUM(Is_Cart_Session),0),2) AS abandonment_rate_pct
FROM cart_sessions GROUP BY Device_Type ORDER BY abandonment_rate_pct DESC;

-- 7. Abandonment by traffic source
SELECT Traffic_Source, SUM(Is_Cart_Session) AS cart_sessions,
       SUM(Is_Abandoned) AS abandoned_cart_sessions,
       ROUND(100.0 * SUM(Is_Abandoned) / NULLIF(SUM(Is_Cart_Session),0),2) AS abandonment_rate_pct
FROM cart_sessions GROUP BY Traffic_Source ORDER BY abandonment_rate_pct DESC;

-- 8. Revenue at risk by traffic source (valid, non-outlier values only)
SELECT Traffic_Source,
       ROUND(SUM(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN Total_Cart_Value ELSE 0 END),2) AS revenue_at_risk,
       COUNT(CASE WHEN Is_Abandoned=1 AND Value_Flag='OK' AND Value_missing=0 THEN 1 END) AS valid_abandoned_carts
FROM cart_sessions GROUP BY Traffic_Source ORDER BY revenue_at_risk DESC;

-- 9. Average session duration by outcome; exclude duration outliers
SELECT CASE WHEN Drop_off_Stage='Success' THEN 'Success' ELSE 'Abandoned / non-success' END AS outcome,
       ROUND(AVG(CASE WHEN Duration_Flag='OK' THEN Session_Duration_Mins END),2) AS average_duration_minutes
FROM cart_sessions GROUP BY outcome;

-- 10. Customer segments (Value Missing is an explicit QA bucket for abandoned carts only)
SELECT Segment, COUNT(*) AS sessions,
       ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM cart_sessions),2) AS share_of_sessions_pct
FROM cart_sessions GROUP BY Segment ORDER BY sessions DESC;
