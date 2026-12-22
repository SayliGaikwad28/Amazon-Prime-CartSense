# Amazon Prime CartSense
## Cart Abandonment & Customer Segmentation Analytics

A data-analytics portfolio case study using a **simulated Amazon-style e-commerce session dataset**. It is not official Amazon data and contains no actual Amazon customer records. Each row represents one shopping session.

## Business questions
- Where do sessions leave the six-stage purchase funnel?
- How does cart abandonment vary by Prime membership, device, and traffic source?
- How much valid abandoned-cart value is at risk?
- Which value-based customer segments and acquisition sources merit further investigation?

## Dataset and data preparation
- Raw input: `data/raw/prime_cart_sessions_RAW.csv` — 1,000 rows and 10 source columns.
- Cleaned output: `data/cleaned/prime_cart_sessions_CLEANED.csv` — 985 rows and 18 columns.
- Removed 15 exact duplicate records; 985 unique session IDs remain.
- Replaced missing Prime status, device type, and traffic source with `Unknown`; left 30 missing session durations blank.
- Flagged 18 missing cart values, 3 negative cart values, 11 value/item outliers, and 6 duration outliers. Flagged records are retained rather than silently deleted.
- Cart-value KPIs exclude missing values and `Value_Flag='Outlier'`; duration averages exclude `Duration_Flag='Outlier'`.
- Of the 18 missing cart values, 9 successful sessions remain in `Purchasers`; 9 abandoned sessions are classified as `Value Missing`.
- Dates in the cleaned dataset use ISO `YYYY-MM-DD` format.

## Headline KPIs
| KPI | Result |
|---|---:|
| Overall conversion rate | 33.71% |
| Cart abandonment rate | 50.30% |
| Revenue at risk | $22,743.88 USD |
| Average abandoned cart value | $71.07 USD |

Definitions: conversion = successful sessions / all sessions; cart abandonment = abandoned cart sessions / all cart sessions. Revenue and average abandoned-cart value use valid, non-outlier abandoned-cart values only.

## Key findings
- Non-Prime cart abandonment is 61.45%, compared with 43.22% for Prime members — an 18.23 percentage-point difference.
- Affiliate traffic has the highest observed traffic-source abandonment rate (60.00%).
- Mobile App has the highest abandonment rate among named device types (53.81%); Desktop is 43.58%.
- The Cart stage has the largest per-stage exit rate (26.65%) among sessions reaching that stage.
- These are descriptive patterns in simulated data, not evidence of causation or actual Amazon performance.

## Recommended actions
1. **Membership:** Test clearer checkout reassurance or a Prime trial/value message for non-Prime shoppers; compare abandonment before and after the test.
2. **Affiliate:** Audit affiliate landing-page relevance and the transition from landing page to cart; monitor abandonment and valid revenue at risk by partner.
3. **Mobile experience:** Conduct a Mobile App checkout usability review and test changes against a control group before rollout.

## Tools and reproducibility
- Microsoft Excel workbook: cleaning log, cleaned data, KPI summary, and dashboard.
- SQLite database and commented SQL analysis queries.
- Python standard-library scripts to execute SQL and validate the core KPIs.

From the project root, run:

```bash
python sql/validate_project.py
python sql/run_all_queries.py
python sql/check_missing.py
```

The database table is `cart_sessions`. The SQL analysis includes data validation, headline KPIs, funnel exits, checkout/payment exits, Prime comparison, device and traffic-source analysis, revenue at risk by source, session duration, and customer segmentation.

## Project structure
```text
Amazon-Prime-CartSense/
├── data/
│   ├── raw/
│   └── cleaned/
├── docs/
│   └── Amazon_Prime_Cart_Abandonment_PRD.docx
├── excel/
│   ├── Amazon_Prime_CartSense_Analysis.xlsx
│   └── prime_cart_sessions_RAW.xlsx
├── reports/
│   └── Amazon_Prime_CartSense_Executive_Summary.docx
├── sql/
│   ├── amazon_prime_cartsense.db
│   ├── queries.sql
│   ├── validate_project.py
│   ├── run_all_queries.py
│   └── check_missing.py
├── README.md
└── .gitignore
```

## Limitations
This is a simulated, single-session-level dataset. The findings are descriptive and should be treated as hypotheses for further testing, not causal conclusions. Revenue at risk is an estimate based on valid abandoned-cart values in the dataset, not realised or recoverable revenue.

## Author
Sayli Gaikwad
