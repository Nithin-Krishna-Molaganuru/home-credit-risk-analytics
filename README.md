# Consumer Credit Risk, EMI Delinquency and Underwriting Analytics

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-336791) ![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811) ![SQL](https://img.shields.io/badge/SQL-CTEs%20%7C%20Window%20Functions-blue)

An end-to-end SQL and Power BI analysis of the Home Credit Default Risk dataset (7 relational tables, 58.4 million raw rows), built from a Business Requirements Document (BRD) for credit risk, underwriting and collections teams. The project uses only PostgreSQL (psql) and Power BI Desktop.

## Business problem
Underwriting and collections teams had no single view linking a borrower's current application, external bureau debt and past EMI behaviour. Without it, the business either approves high-risk borrowers or over-rejects good repeat customers.

## Objectives
Quantify baseline risk and exposure, find early-warning signals, evaluate prior-refusal and contract-type effects, and deliver a reconciled PostgreSQL source of truth feeding a 3-page Power BI dashboard, with at least 4 quantified recommendations. See `docs/RTM.md` for every requirement and its evidence.

## Architecture
```mermaid
flowchart LR
    A[7 raw CSVs] --> B[raw schema]
    B --> C[staging: application view and 6 child aggregates]
    C --> D[stg_loan_master materialized view]
    D --> E[reporting: fact_loan and 7 dimensions]
    E --> F[Power BI, 3 pages]
```
Child tables (bureau, bureau balance, previous applications, installments, POS cash, credit card) are aggregated to one row per borrower **before** joining, so loan amounts are never double counted.

## Key results
| Metric | Value |
|---|---|
| Loans analysed | 307,511 |
| Total credit exposure | 184,207,084,195.50 |
| Default rate | 8.07% (24,825 loans) |
| Capital at risk | 13,846,851,949.50 |

| Finding | Evidence |
|---|---|
| Default falls with age | 11.44% under 30, down to 4.92% at 60+ |
| Short job tenure is riskiest | 11.18% under 2 years vs 5.19% at 10+ years |
| Bureau overdue is the strongest signal | 15.78% vs 7.62% without; 13.95% even for borrowers never late |
| Prior refusals predict default | 7.07% (none) to 12.61% (3+) |
| High EMI burden alone is not a warning | 6.89% default for high-burden-only loans |
| Risk flags stack | 7.08% (0 flags), 9.78% (1), 12.54% (2), 17.76% (3, only 107 loans) |

## Recommendations
| # | Action | Evidence |
|---|---|---|
| 1 | Manual review for bureau overdue records | 15.78% vs 7.62%; 3,594 loans |
| 2 | Tighter review at 3+ prior refusals | 12.61% vs 7.07%; 31,021 loans |
| 3 | Early-collections watchlist for late rate over 25% | 12.69% default; 25,609 loans |
| 4 | Extra verification for under 2 years of employment | 11.18% vs 5.19%; 58,259 loans |
| 5 | Referral queue for borrowers with 2+ risk flags | 12.60% default; 9,177 loans (3.0%) |
| 6 | Do not reject on annuity-to-income alone | 6.89% default; 23,440 loans |

Details and caveats: `reports/executive_summary.md`.

## Dashboard
### Page 1: Portfolio Overview
![Page 1 of the dashboard: portfolio KPIs and default rate by age, income, contract type and tenure](reports/page1_portfolio_overview.png)

### Page 2: Underwriting and Bureau Risk
![Page 2 of the dashboard: bureau, prior-refusal and risk-flag views](reports/page2_underwriting_bureau_risk.png)

### Page 3: EMI Delinquency and Collections
![Page 3 of the dashboard: installment behaviour and the collections-priority matrix](reports/page3_emi_delinquency_collections.png)

## Data quality and reconciliation
- Raw loads reconciled to source row counts (difference 0 for all 7 tables).
- Sentinel `365243` in `days_employed` (55,374 rows) converted to NULL; 4 `XNA` gender values converted to NULL.
- Fan-out check: after joining all tables, row count (307,511), credit total and default count are unchanged.
- 34 PASS/FAIL checks across staging and reporting layers (`sql/03_data_quality/`), and dashboard values match SQL output.

## What this project demonstrates
- Layered SQL modelling (raw, staging, reporting) with CTEs, `FILTER` aggregates, window functions and a materialized view.
- Join fan-out prevention and reconciliation of every layer back to one baseline.
- Profiling a BRD formula against the data and documenting the deviation (annuity x12).
- Star schema design and DAX measures for a 3-page Power BI dashboard.

## Documentation
- `docs/RTM.md`: requirements traceability matrix
- `docs/assumptions_and_deviations.md`: assumptions, BRD deviations and limitations
- `docs/01_BRD.md` and `docs/02_Data_Dictionary.md`: business requirements and data audit
- `reports/query_outputs/`: saved results of the QA, analysis and reconciliation queries

## Project structure
```
home-credit-risk-analytics/
├── data/raw/                  Kaggle CSVs (git-ignored, 2.6+ GB)
├── docs/                      BRD, data dictionary, RTM, assumptions log
├── powerbi/                   home_credit_dashboard.pbix
├── reports/                   executive summary and dashboard screenshots
│   └── query_outputs/         saved output of every query and check
└── sql/
    ├── export_outputs.sql     regenerates the saved outputs in reports/query_outputs/
    ├── 01_schema_raw/         create database, tables and CSV load
    ├── 02_staging/            cleaned views and child aggregates (01 to 08)
    ├── 03_data_quality/       profiling and PASS/FAIL checks
    ├── 04_analysis/           business-question queries (Q1 to Q6)
    └── 05_reporting/          star schema for Power BI
```

## How to run
1. Download the Kaggle Home Credit Default Risk files into `data/raw/` (not committed; see `.gitignore`). Only the 7 core tables are loaded; the test file is not used (BR-09).
2. Create the database: `psql -U postgres -d postgres -f sql/01_schema_raw/00_create_database.sql`
3. From the repo root, load the raw tables: `psql -d credit_risk_analytics -f sql/01_schema_raw/01_schema_and_load.sql`
4. Optional raw-data profiling: `sql/03_data_quality/00_stage2_profiling_qa.sql`
5. Run `sql/02_staging/` files in numeric order (01 to 08), running each matching check in `sql/03_data_quality/` (every row should say PASS).
6. Run `sql/05_reporting/01_reporting_layer.sql`, then `04_check_reporting.sql`.
7. Run the queries in `sql/04_analysis/`. Their saved results are in `reports/query_outputs/`.
8. Open `powerbi/home_credit_dashboard.pbix`, point the PostgreSQL source at your server and refresh.

## Scope and limitations
Descriptive analytics only; predictive modelling is out of scope in the BRD. Results are associations in historical data, not proof of cause. See `docs/assumptions_and_deviations.md`.

## Author
Nithin Krishna Molaganuru | https://www.linkedin.com/in/nithin-krishna-molaganuru/ | https://github.com/Nithin-Krishna-Molaganuru
