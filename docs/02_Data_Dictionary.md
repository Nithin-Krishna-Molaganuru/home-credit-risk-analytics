# Data Dictionary & Stage 2 Data Quality Audit Report
**Project:** Consumer Credit Risk, EMI Delinquency & Underwriting Optimization Analytics  
**Database:** `credit_risk_analytics` (PostgreSQL 16)  
**Source Dataset:** Home Credit Default Risk (7 Relational Tables, 58,441,149 Total Raw Rows)  

---

## 1. Table Inventory & Row-Count Reconciliation

All 7 raw CSV files were bulk-loaded into the `raw` schema and reconciled against source line counts (`diff = 0` across every table):

| Schema.Table | Grain (1 Row Represents) | Primary / Join Keys | Raw Rows Loaded | Matched Train Borrowers (`sk_id_curr`) | Unlabeled Test-Only Rows Excluded in Staging |
| :--- | :--- | :--- | ---: | ---: | ---: |
| `raw.application_train` | 1 Current Loan Application | PK: `sk_id_curr` | 307,511 | 307,511 (100%) | 0 |
| `raw.bureau` | 1 External Credit Bureau Line | PK: `sk_id_bureau`, IDX: `sk_id_curr` | 1,716,428 | 263,491 (85.7% of train) | 251,103 |
| `raw.bureau_balance` | 1 Monthly Snapshot of a Bureau Line | IDX: `sk_id_bureau` | 27,299,925 | *(joins via `bureau`)* | *(filtered via `bureau`)* |
| `raw.previous_application` | 1 Prior Internal Loan Application | PK: `sk_id_prev`, IDX: `sk_id_curr` | 1,670,214 | 291,057 (94.6% of train) | 256,513 |
| `raw.pos_cash_balance` | 1 Monthly Snapshot of Prior POS/Cash Loan | IDX: `sk_id_curr`, `sk_id_prev` | 10,001,358 | 289,444 (94.1% of train) | 1,457,983 |
| `raw.credit_card_balance` | 1 Monthly Snapshot of Prior Credit Card | IDX: `sk_id_curr`, `sk_id_prev` | 3,840,312 | 86,905 (28.3% of train) | 612,347 |
| `raw.installments_payments` | 1 Historical EMI Installment Payment | IDX: `sk_id_curr`, `sk_id_prev` | 13,605,401 | 291,643 (94.8% of train) | 2,013,809 |

### Portfolio Baseline (Reconciled Source of Truth)
- **Total Evaluated Loans:** `307,511`
- **Repaid / No Difficulty (`target = 0`):** `282,686` loans (`91.93%`) — Total Credit Exposure: `170,360,232,246.00` (`92.48%`), Avg Loan: `602,648.28`
- **Default / Payment Difficulty (`target = 1`):** `24,825` loans (`8.07%`) — Capital at Risk: `13,846,851,949.50` (`7.52%`), Avg Loan: `557,778.53`
- **Total Portfolio Credit Exposure:** `184,207,084,195.50`

---

## 2. Stage 2 Data Quality Findings & Remediation Rules

| Table | Anomaly / Edge Case Discovered (Exact QA Count) | Business Risk if Uncleaned | Remediation Rule Applied in Stage 3 (`staging.*`) |
| :--- | :--- | :--- | :--- |
| `raw.application_train` | `days_employed = 365243` in **55,374** rows (**99.98%** of Pensioners = 55,352; **100%** of Unemployed = 22) | Skews average employment tenure to +1,000 years in the future | Convert `days_employed = 365243` to `NULL` |
| `raw.application_train` | `code_gender = 'XNA'` in **4** rows | Pollutes gender breakdown visuals | Convert `'XNA'` to `NULL` (`Unknown`) |
| `raw.application_train` | `amt_income_total` max = **117,000,000.00** (**3** rows > 10M vs. median **147,150.00**) | Distorts mean income & averages | Keep raw value for exposure reconciliation, flag `is_extreme_income_outlier` & use median/tiers |
| `raw.application_train` | `amt_annuity IS NULL` (**12** rows); `amt_goods_price IS NULL` (**278** rows) | Division or ratio nulls | Guard ratios with `NULLIF(..., 0)`; preserve rows |
| `raw.previous_application` | `365243` placeholder in `days_first_drawing` (**934,444**), `days_first_due` (**40,645**), `days_last_due_1st_version` (**93,864**), `days_last_due` (**211,221**), `days_termination` (**225,913**) | Corrupts loan lifecycle duration calculations | Convert `= 365243` to `NULL` |
| `raw.installments_payments` | **2,905** rows missing `amt_payment`/`days_entry_payment`; **290** rows with `amt_instalment = 0` | Division-by-zero crash on payment coverage ratio | Guard denominator with `NULLIF(amt_instalment, 0)` |
| `raw.installments_payments` | **1,146,669** late installments (`DPD > 0`); **1,295,493** underpaid rows; avg DPD = **-8.79d**, max DPD = **2,884d** | Early payments (`DPD < 0`) offset late payments if averaged naively | Track both `avg_days_diff` AND `GREATEST(days_entry_payment - days_instalment, 0)` for positive DPD |
| `raw.bureau` | **8,418** negative `amt_credit_sum_debt` rows; **66,582** rows with `amt_credit_sum = 0`; **4,158** overdue amount lines; **4,217** overdue days lines | Division-by-zero on debt ratio; negative debt reduces portfolio debt totals | Clamp debt with `GREATEST(amt_credit_sum_debt, 0)` for exposure; guard ratio with `NULLIF(..., 0)` |
| `raw.credit_card_balance` | **753,823** rows with `amt_credit_limit_actual = 0`; **342,354** over-limit rows; **2,345** negative balance rows; **153,355** DPD > 0 rows | Division-by-zero on credit utilization % | Guard utilization formula with `NULLIF(amt_credit_limit_actual, 0)` |
| All 5 Child Tables | Contain **251K–2.01M** unlabeled test-only rows (`sk_id_curr` not in `application_train`) | Wasted compute & mismatched totals | Filter child tables using `EXISTS` / `INNER JOIN` on `raw.application_train(sk_id_curr)` |

---

## 3. Key Column Dictionary (Core Analytical Fields)

### A. `raw.application_train` (122 Columns — Core Analytical Subset)
| Column | PostgreSQL Type | Null % | Business Description |
| :--- | :--- | ---: | :--- |
| `sk_id_curr` | `INTEGER` (PK) | 0.00% | Unique ID of current loan application |
| `target` | `INTEGER` | 0.00% | `1` = client experienced severe payment difficulties; `0` = repaid without difficulty |
| `name_contract_type` | `VARCHAR(32)` | 0.00% | `Cash loans` or `Revolving loans` |
| `code_gender` | `VARCHAR(32)` | 0.00% | Gender (`F`, `M`; 4 `'XNA'` cleaned to `NULL`) |
| `amt_income_total` | `DOUBLE PRECISION` | 0.00% | Client's stated annual income |
| `amt_credit` | `DOUBLE PRECISION` | 0.00% | Total loan principal disbursed |
| `amt_annuity` | `DOUBLE PRECISION` | 0.00% | Periodic loan installment (EMI) |
| `amt_goods_price` | `DOUBLE PRECISION` | 0.09% | Price of goods for consumer loans |
| `name_income_type` | `VARCHAR(36)` | 0.00% | Income source (`Working`, `Commercial associate`, `Pensioner`, `State servant`, etc.) |
| `name_education_type` | `VARCHAR(45)` | 0.00% | Highest education level achieved |
| `name_family_status` | `VARCHAR(36)` | 0.00% | Marital / family status |
| `name_housing_type` | `VARCHAR(35)` | 0.00% | Housing situation (`House / apartment`, `With parents`, `Rented apartment`, etc.) |
| `days_birth` | `INTEGER` | 0.00% | Client age in days relative to application (negative; range 20.5–69.1 yrs) |
| `days_employed` | `INTEGER` | 0.00% | Days before application current job started (`365243` = sentinel for unemployed/retired) |
| `occupation_type` | `VARCHAR(37)` | 31.35% | Client occupation category |
| `region_rating_client_w_city` | `INTEGER` | 0.00% | Internal region+city risk rating (`1`, `2`, `3`) |
| `organization_type` | `VARCHAR(38)` | 0.00% | Employer industry / organization type |
| `ext_source_1`, `2`, `3` | `DOUBLE PRECISION` | 56.4% / 0.2% / 19.8% | Normalized external credit bureau scores (`0` to `1`) |

### B. `raw.bureau` & `raw.bureau_balance`
| Table | Column | PostgreSQL Type | Null % | Business Description |
| :--- | :--- | :--- | ---: | :--- |
| `bureau` | `sk_id_bureau` | `INTEGER` (PK) | 0.00% | Unique ID of external credit bureau loan |
| `bureau` | `sk_id_curr` | `INTEGER` | 0.00% | Links to `application_train.sk_id_curr` |
| `bureau` | `credit_active` | `VARCHAR(32)` | 0.00% | Status (`Active`, `Closed`, `Sold`, `Bad debt`) |
| `bureau` | `credit_day_overdue` | `INTEGER` | 0.00% | Days past due on external credit at application time |
| `bureau` | `amt_credit_sum` | `DOUBLE PRECISION` | 0.00% | Original credit limit / loan amount on bureau line |
| `bureau` | `amt_credit_sum_debt` | `DOUBLE PRECISION` | 15.01% | Current outstanding debt on bureau line |
| `bureau` | `amt_credit_sum_overdue` | `DOUBLE PRECISION` | 0.00% | Current overdue amount on bureau line |
| `bureau` | `credit_type` | `VARCHAR(60)` | 0.00% | External loan product (`Consumer credit`, `Credit card`, `Car loan`, `Mortgage`, etc.) |
| `bureau_balance` | `months_balance` | `INTEGER` | 0.00% | Month relative to current application (`-1` = most recent) |
| `bureau_balance` | `status` | `VARCHAR(32)` | 0.00% | `C` closed, `X` unknown, `0` no DPD, `1..5` DPD buckets (`1–30` up to `120+`/written off) |

### C. `raw.previous_application`, `raw.installments_payments`, `raw.pos_cash_balance`, `raw.credit_card_balance`
| Table | Key Columns | Business Description |
| :--- | :--- | :--- |
| `previous_application` | `sk_id_prev` (PK), `sk_id_curr`, `name_contract_status`, `amt_application`, `amt_credit`, `code_reject_reason`, `name_yield_group`, `days_decision` | Prior internal loan applications (`Approved`, `Refused`, `Canceled`, `Unused offer`) and requested vs. granted amounts |
| `installments_payments` | `sk_id_prev`, `sk_id_curr`, `days_instalment`, `days_entry_payment`, `amt_instalment`, `amt_payment` | Scheduled vs. actual payment dates (`DPD = days_entry_payment - days_instalment`) and amounts (`amt_payment / amt_instalment`) |
| `pos_cash_balance` | `sk_id_prev`, `sk_id_curr`, `months_balance`, `name_contract_status`, `sk_dpd`, `sk_dpd_def` | Monthly DPD & remaining installment snapshots on prior POS / cash loans |
| `credit_card_balance` | `sk_id_prev`, `sk_id_curr`, `months_balance`, `amt_balance`, `amt_credit_limit_actual`, `amt_drawings_current`, `sk_dpd` | Monthly revolving credit card balances, limits, drawings, and DPD |
