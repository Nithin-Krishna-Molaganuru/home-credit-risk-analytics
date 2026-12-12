# Requirements Traceability Matrix (Final)

Requirement IDs (BR-xx, BQ-xx) were created for this project because the BRD has none. Every "Evidence" cell points to a file or a result produced by code that was run.

| Req | Requirement | Status | Evidence |
|---|---|---|---|
| BR-01 | Baseline default rate and exposure | Met | `sql/04_analysis/01_q01_portfolio_segments.sql`; Dashboard Page 1. Baseline: 307,511 loans, 8.07% default, capital at risk 13,846,851,949.50 |
| BR-02 | Early-warning signals (DPD, underpayment, bureau overdue) | Met | Q3 (bureau), Q4 (repayment); Dashboard Pages 2 and 3 |
| BR-03 | Prior rejections and contract type vs default | Met | Q1 (Cash 8.35% vs Revolving 5.48%); Q5 (0 refusals 7.07% to 3+ refusals 12.61%) |
| BR-04 | PostgreSQL source of truth feeding a 3-page Power BI dashboard | Met | `reporting.fact_loan` + 7 dims; `powerbi/home_credit_dashboard.pbix` (3 pages) |
| BR-05 | 100% SQL-to-Power BI reconciliation, no fan-out | Met | SQL: 5 + 5 + 11 + 13 checks all PASS (`sql/03_data_quality/`). Dashboard cards and chart values agree with SQL output. Card checks: debt ratio 0.3277, late rate 8.57%, payment coverage 1.0092. Save a full-precision screenshot (card display units = None) in `reports/` |
| BR-06 | At least 4 quantified recommendations | Met | 6 recommendations in `reports/executive_summary.md`, each tied to a saved query output |
| BR-07 | Aggregate child tables to `sk_id_curr` before joining | Met | 6 staging views; borrower and row counts match QA; `stg_loan_master` credit total unchanged at 184,207,084,195.50 |
| BR-08 | Convert sentinels to NULL | Met (fields used) | 55,374 `days_employed` and 4 gender values cleaned. Sentinel columns in `previous_application` are never selected |
| BR-09 | Train data only | Met | Child tables filtered to `raw.application_train` borrowers |
| BR-10 | Use official KPI definitions | Met, with documented deviations | See `docs/assumptions_and_deviations.md` (annuity x12, bureau debt ratio wording) |
| BQ-01 | Portfolio baseline by segment | Met | Q1 |
| BQ-02 | Pareto of defaulted principal | Met | Q2. Finding: defaulted principal is not concentrated beyond loan volume; Laborers and Drivers over-index |
| BQ-03 | External bureau risk | Met | Q3 |
| BQ-04 | Internal repayment and DPD behaviour | Met | Q4 |
| BQ-05 | Previous application history | Met | Q5 |
| BQ-06 | Threshold rules for underwriting and collections | Met | Q6 (`07_q06_threshold_rule.sql`); Dashboard Page 2 table |
| (none) | Predictive ML, SHAP, Streamlit | Descoped | BRD Section 3 lists predictive ML and scoring APIs as out of scope |
