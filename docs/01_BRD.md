# Business Requirements Document (BRD)
**Project Title:** Consumer Credit Risk, EMI Delinquency & Underwriting Optimization Analytics  
**Document Version:** 1.0  
**Prepared By:** Data Analyst (Risk & Portfolio Analytics)  
**Target Stakeholders:** Head of Credit Risk, Collections Operations Lead, Underwriting Policy Team  
**Status:** Approved for Stage 2 Execution  

---

## 1. Executive Background & Problem Statement
The lending business offers cash and consumer loans across diverse borrower segments. While loan origination volume has grown, credit losses from payment defaults and late EMI installments directly erode net portfolio profitability. Currently, underwriting and collections teams lack a unified, relational view connecting a borrower's **current loan application**, **external credit bureau debt**, and **historical internal EMI repayment behavior**.

**Core Problem:** Without granular visibility into *which* borrower profiles, prior application patterns, and early installment delays drive defaults, the business risks either:
1. Approving high-risk borrowers (causing capital write-offs), OR
2. Over-rejecting creditworthy repeat borrowers (losing profitable interest revenue).

---

## 2. Business Objectives & Success Criteria
1. **Quantify Portfolio Risk & Capital Exposure:** Establish baseline default rates and total loan principal exposed to high-risk segments.
2. **Identify Early Warning Signals:** Measure how historical late payments (DPD), underpayments, and external bureau overdue balances correlate with current loan defaults.
3. **Evaluate Historical Underwriting Rules:** Assess whether borrowers with previous internal rejections or specific loan types (Cash vs. Revolving) carry disproportionately higher default risk.
4. **Deliver Decision-Ready Reporting:** Build a single source of truth in PostgreSQL feeding an interactive 3-page Power BI executive dashboard.

**Success Criteria:**
- 100% SQL-to-Power BI metric reconciliation (zero fan-out/double-counting across 1-to-many joins).
- Delivery of at least **4 quantified, actionable policy/collections recommendations** backed by SQL evidence.

---

## 3. Project Scope

### In-Scope
- Historical analysis of disbursed loans with known repayment outcomes (`TARGET` available in `application_train.csv`).
- Multi-table relational modeling across all 7 borrower, bureau, previous application, and installment tables.
- Standardized SQL staging views, data quality checks, and Star Schema reporting views in PostgreSQL.
- Interactive Power BI Executive Dashboard (Portfolio Overview, Underwriting & Bureau Risk, EMI Delinquency & Collections).

### Out-of-Scope (Explicitly Excluded)
- Unlabeled holdout applications lacking ground-truth default outcomes (`application_test.csv` / `sample_submission.csv` excluded from default-rate calculations).
- Predictive Machine Learning / automated real-time credit scoring APIs (this engagement focuses on diagnostic & descriptive decision intelligence for policy and collections teams).
- Personally Identifiable Information (dataset is anonymized by borrower/application IDs `SK_ID_CURR`, `SK_ID_BUREAU`, `SK_ID_PREV`).

---

## 4. Key Business Questions to Answer
1. **Portfolio Baseline:** What is our overall loan volume, total disbursed credit, average ticket size, and portfolio default rate by contract type, income tier, and employment/age segment?
2. **Capital at Risk:** Which borrower segments represent a small share of customers but drive a disproportionate share (Pareto 80/20) of defaulted principal?
3. **External Bureau Risk:** How does the number of active external bureau loans, active credit debt-to-income ratio, or any prior bureau overdue record impact current default probability?
4. **Internal Repayment & DPD Behavior:** Do borrowers with historical late EMI payments (`DPD > 0`) or partial underpayments (`Paid < Scheduled`) default at significantly higher rates on subsequent loans?
5. **Previous Application History:** How do borrowers with previously *refused* or *canceled* internal applications perform when later approved?
6. **Collections & Underwriting Action:** What specific threshold rules (e.g., Bureau Overdue flag + High Annuity-to-Income + Prior Late DPD) can flag high-risk applications before disbursement or prioritize early collections?

---

## 5. Official KPI Glossary & Definitions

| KPI Name | Business Definition | Formula / Logic |
| :--- | :--- | :--- |
| **Total Disbursed Loans** | Count of unique evaluated loans | `COUNT(DISTINCT sk_id_curr)` |
| **Total Credit Exposure** | Sum of loan principal disbursed | `SUM(amt_credit)` |
| **Portfolio Default Rate (%)** | Share of loans resulting in payment difficulty | `SUM(target) / COUNT(DISTINCT sk_id_curr)` |
| **Capital at Risk (Defaulted Principal)** | Total credit amount tied to defaulted loans | `SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)` |
| **Annuity-to-Income Ratio (Burden)** | Annualized EMI burden relative to stated income | `(amt_annuity * 12) / amt_income_total` |
| **Credit-to-Income Ratio** | Loan principal relative to annual income | `amt_credit / amt_income_total` |
| **Installment DPD (Days Past Due)** | Days late on an EMI payment | `days_entry_payment - days_instalment` |
| **Late Installment Rate (%)** | % of historical installments paid past due date | `COUNT(DPD > 0) / COUNT(all installments)` |
| **Payment Coverage Ratio** | Share of scheduled EMI actually paid | `amt_payment / amt_instalment` |
| **Bureau Active Debt Ratio** | Active external debt vs. total external credit | `SUM(amt_credit_sum_debt) / SUM(amt_credit_sum)` |

---

## 6. Source Data Entities (7 Core Tables)
1. **Current Applications (`application_train.csv`):** Core loan grain (1 row = 1 current loan `SK_ID_CURR`) with demographics, income, loan amount, and `TARGET`.
2. **Credit Bureau (`bureau.csv`):** External credit lines reported per borrower (`SK_ID_BUREAU` per `SK_ID_CURR`, 1-to-many).
3. **Bureau Monthly Balances (`bureau_balance.csv`):** Monthly status snapshots of bureau loans (1-to-many with `bureau`).
4. **Previous Internal Applications (`previous_application.csv`):** Past loan requests with our company (`SK_ID_PREV` per `SK_ID_CURR`: Approved, Refused, Canceled).
5. **Installment Payments (`installments_payments.csv`):** Historical EMI payment dates & amounts vs. scheduled due dates & amounts.
6. **POS / Cash Loan Balances (`POS_CASH_balance.csv`):** Monthly status and DPD history of past POS/cash loans.
7. **Credit Card Balances (`credit_card_balance.csv`):** Monthly credit utilization, drawings, and DPD on past credit cards.

---

## 7. Assumptions, Risks & Mitigation
- **Risk — Join Fan-Out (Double Counting):** Joining 1 current loan directly to millions of installment or bureau rows will duplicate `amt_credit` and inflate totals.  
  *Mitigation:* Aggregate child tables (`bureau`, `installments_payments`, `previous_application`, `pos_cash_balance`, `credit_card_balance`) strictly to the `sk_id_curr` grain in staging views before joining to the fact table.
- **Risk — Sentinel / Placeholder Values:** Historical banking datasets often use placeholder numbers (e.g., `365243` for missing employment days) or extreme income outliers.  
  *Mitigation:* Profile all numeric fields in Stage 2 and convert sentinel values to `NULL` in staging views.
