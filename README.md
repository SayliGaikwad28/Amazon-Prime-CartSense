# Amazon Prime CartSense
## Cart Abandonment & Customer Segmentation Analytics

A beginner analytics portfolio project using a **simulated Amazon-style e-commerce dataset**. This is a training case study, not official Amazon data. One row represents one shopping session.

## Business questions
- Where do sessions leave the six-stage shopping funnel?
- How does cart abandonment vary by Prime status, device, and traffic source?
- How much valid abandoned-cart value is at risk?
- Which rule-based customer segments should be prioritised?

## Dataset and cleaning
- Raw input: `data/raw/prime_cart_sessions_RAW.csv` (1,000 rows, 10 columns).
- Cleaned output: `data/cleaned/prime_cart_sessions_CLEANED.csv` (985 rows, 18 columns).
- Removed 15 exact duplicate rows; text blanks in Prime status/device/source are represented as `Unknown`.
- Left 30 missing session durations blank; flagged 18 missing cart values, 3 negative values, 11 value/item outliers, and 6 duration outliers.
- Dates are standardised to ISO `YYYY-MM-DD`. Flagged records are retained; value calculations exclude missing cart values and value outliers, while duration averages exclude duration outliers.

## Headline KPIs
| KPI | Result |
|---|---:|
| Overall conversion rate | 33.71% |
| Cart abandonment rate | 50.30% |
| Revenue at risk | $22,743.88 USD |
| Average abandoned cart value | $71.07 USD |

## Tools
Microsoft Excel, SQLite, SQL, Python (for reproducible data preparation/validation), Git/GitHub.

## Project structure
```text
Amazon-Prime-CartSense/
├── data/raw/                  # untouched source data
├── data/cleaned/              # cleaned, ISO-date CSV
├── docs/                      # original PRD
├── excel/                     # analysis workbook and dashboard
├── sql/                       # SQLite database and commented queries
├── dashboard/                # dashboard export area
├── reports/                   # executive summary
├── screenshots/               # optional screenshots
├── README.md
└── .gitignore
```

## Run the SQL analysis
1. Open `sql/amazon_prime_cartsense.db` with DB Browser for SQLite or another SQLite client.
2. Open `sql/queries.sql`.
3. Run each numbered query.

The database table is named `cart_sessions`. The SQL file includes data validation, headline KPIs, funnel exit rates, late-stage abandonment, Prime/device/source comparisons, revenue at risk by source, duration by outcome, and customer segments.

## Key findings
- 18.23 percentage-point higher cart abandonment for Non-Prime than Prime members.
- Highest known device abandonment: Mobile App (53.81%).
- Highest known traffic-source abandonment: Affiliate (60.00%).

See `reports/Amazon_Prime_CartSense_Executive_Summary.docx` for findings and three recommendations.

## Author
Sayli Gaikwad
