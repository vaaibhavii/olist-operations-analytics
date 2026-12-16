# Marketplace Operations Analytics (Olist)

**Question:** what drives bad reviews and low repeat purchases on a large e-commerce marketplace, and what should the business fix first?

**Live dashboard:** [Olist Operations Dashboard on Tableau Public](https://public.tableau.com/app/profile/vaibhavi.ajila/viz/OlistOperationsAnalytics/OlistOperationsDashboard_)
**Recommendation memo:** [`memo.pdf`](memo.pdf) · **Excel impact model:** [`excel/olist_impact_model.xlsx`](excel/olist_impact_model.xlsx)

![Olist operations dashboard](dashboard/dashboard.png)

## Key findings

| # | Finding | Evidence |
|---|---|---|
| 1 | Late deliveries drive bad reviews | On-time orders average **4.29★**, late orders **2.27★**. 62% of late orders get 1–2 stars vs 9% of on-time orders. 8+ days late: **1.70★** |
| 2 | Sellers cause much of the lateness | When the seller hands over to the courier late, **20.8%** of orders arrive late vs **5.4%** when on time (~4×) |
| 3 | Few customers return, and a late first order makes it worse | Only ~3% of customers order twice. After a late first order **2.57%** return vs **3.12%** after an on-time one (~18% fewer) |
| 4 | The business case is reputation, not repeat revenue | Excel what-if model: cutting the late rate from 6.8% to 4% avoids **~1,150 bad reviews a year** but adds only **~12 returning customers** (~R$1,700). Retention needs its own plan |
| 5 | Where to act | **SP** has the most late orders in total (1,820) despite a 4.5% rate; **MA, CE, BA** have the highest late rates (12–17%) |

## Recommendations
1. Enforce seller hand-over deadlines with a seller scorecard (KPI: % of orders handed over late).
2. Fix courier performance in SP and RJ; set realistic delivery estimates in MA, CE, BA (KPI: late % by state and month).
3. Proactively contact customers whose orders will be late, with a voucher (KPI: review score of late orders, repeat rate).

## Data
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce): ~100k orders (2016–2018) across 9 linked tables.

## Tools and techniques
PostgreSQL (joins, CTEs, window functions, `CASE`, filtered aggregates) · Excel (COUNTIFS/AVERAGEIFS summaries, what-if scenario model, chart) · Tableau Public · data validation with row-count checks

## Repository structure
```
sql/
  01_create_tables.sql              schema for the 9 tables
  02_load_data.sql                  loads the CSVs (run in psql)
  03_check_and_warmup.sql           row-count checks + first questions
  04_joins_delivery_vs_reviews.sql  delivery delay vs review score
  05_sellers_categories_retention.sql  sellers, categories, retention, monthly trend
  06_excel_exports.sql              order-level export + model inputs for Excel
excel/
  olist_impact_model.xlsx           what-if model, summary checks, 96k-order data sheet
dashboard/                          CSVs exported for the Tableau dashboard + screenshot
memo.pdf                            one-page recommendation memo
```

## How to reproduce
1. Install PostgreSQL and create a database named `olist`.
2. Download the dataset from Kaggle into `data/`.
3. Run `sql/01_create_tables.sql`, then `\i sql/02_load_data.sql` in psql from the project folder.
4. Run `sql/03_check_and_warmup.sql` and check the row counts match.
5. Run the analysis files 04 and 05.

## Limitations
- The link between late delivery and returning is measured, but other factors can also play a part. An A/B test would confirm the effect.
- One Brazilian marketplace, 2016–2018.
