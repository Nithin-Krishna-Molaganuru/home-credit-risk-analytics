# Assumptions, Deviations and Limitations

Every number here comes from a query that was run in this project.

## Assumptions

| ID | Assumption | Why / evidence |
|---|---|---|
| A1 | Income tiers: under 100k, 100-150k, 150-250k, 250k+ | Chosen around the median income of 147,150. Resulting tiers: 63,698 / 91,591 / 112,444 / 39,778 loans |
| A2 | Age bands are decades (under 30, 30-39, 40-49, 50-59, 60+) | Ages in the data run from 20.5 to 69.1 years, so every loan falls in a band |
| A3 | Incomes above 10M are flagged (`is_extreme_income_outlier`), not removed | 3 rows; keeping them keeps total exposure reconciled to 184,207,084,195.50 |
| A4 | NULL bureau debt is treated as 0, and negative debt is clamped to 0 | 8,418 negative-debt rows in the raw data |
| A5 | Late-installment rate uses all installments as the denominator, as the BRD defines it | The 2,905 raw rows with a missing payment count as neither late nor underpaid |
| A6 | Missing history means "no history", not "no risk" | Child tables are LEFT JOINed, with `has_*_history` flags and separate "No history" segments |
| A7 | BQ-06 thresholds: bureau overdue record; annuity/income of 0.30 or more; installment late rate above 10% | 0.30 is about the top decile of the no-x12 ratio (p90 = 3.620 / 12 = 0.30); 10% sits just under the late-rate p75 of 11.11 |
| A8 | Bureau debt-ratio bands (0, up to 50%, 50-100%, over 100%) and max-DPD buckets (0, 1-30, 31+) | Chosen as readable starting points; the over-100% band is small (1,582 loans) |
| A9 | Staging views select only the columns the business questions need | The 365243 sentinels in `previous_application` day-columns are therefore never used |
| A10 | `stg_loan_master` is a materialized view | Recomputing six aggregates on every query was slow; refresh it if staging logic changes |

## Deviations from the BRD

| ID | BRD item | What was done | Evidence |
|---|---|---|---|
| D1 | Annuity-to-Income = (amt_annuity x 12) / income | Both versions are exposed in `reporting.fact_loan`: `annuity_to_income_brd` (x12) and `annuity_to_income_raw` (no x12). BQ-06 uses the no-x12 version | Profile of the BRD version: median 1.954, p75 2.749, p90 3.620. A median above 1 means most borrowers would spend more than their whole income on EMIs, which is not a credible burden. The data does not say what period the annuity covers |
| D2 | Bureau Active Debt Ratio = SUM(debt) / SUM(credit) | Followed as written: it sums all bureau lines, not only active ones | Dashboard value 32.77% matches SQL (0.3277) |
| D3 | Predictive ML is out of scope in the BRD | No models, SHAP or Streamlit were built | BRD Section 3 |
| D4 | Payment Coverage = amt_payment / amt_instalment | Computed as SUM(paid) / SUM(scheduled) over train borrowers | Dashboard value 100.92% matches SQL (1.0092). A value above 100% means borrowers paid slightly more than scheduled overall |

## Findings that differ from what the BRD expected

- **BQ-02 (Pareto):** defaulted principal is not concentrated beyond loan volume. The top 6 of 19 occupation groups hold 82.56% of capital at risk but about 81.7% of loans. Laborers (17.95% of loans, 22.47% of capital at risk) and Drivers (6.05% vs 8.56%) over-index.
- **No bureau history is riskier than a clean bureau record** (10.12% vs 7.62%), while **no installment history is the lowest-risk group** (5.98%).
- **High annuity burden alone does not raise risk:** 23,440 loans with only that flag default at 6.89%, below the no-flag group's 7.08%.

## Limitations

- Results are associations in historical data, not proof of cause. Any policy change should be piloted and monitored.
- 31.35% of loans have no occupation recorded (shown as "Unknown").
- There is no date field, so trends over time cannot be analysed.
- Some matrix cells are small (for example 166 and 488 loans), so conclusions rely on the larger cells.
- The BQ-06 rule is precise but has low coverage: loans with 2+ flags are 3.0% of the book and capture 4.7% of defaults.
- POS/cash and credit-card aggregates were built and reconciled, but no business question required deeper analysis of them, so they do not appear on the dashboard.
- The data does not state a currency, so amounts are reported in the dataset's own units.
