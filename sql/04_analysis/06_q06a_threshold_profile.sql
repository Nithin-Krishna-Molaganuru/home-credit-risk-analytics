-- Covers: BQ-06 (profiling only). Used to choose thresholds from data, not guesses.
-- Also tests the BRD's x12 annuity assumption (see note below).
SELECT
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY annuity_to_income)::numeric, 3) AS ati_p50,
    ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY annuity_to_income)::numeric, 3) AS ati_p75,
    ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY annuity_to_income)::numeric, 3) AS ati_p90,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY amt_credit / NULLIF(amt_annuity, 0))::numeric, 1) AS implied_payments_p50,
    ROUND(PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY inst_late_rate_pct)::numeric, 2) AS late_rate_p50,
    ROUND(PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY inst_late_rate_pct)::numeric, 2) AS late_rate_p75,
    ROUND(PERCENTILE_CONT(0.90) WITHIN GROUP (ORDER BY inst_late_rate_pct)::numeric, 2) AS late_rate_p90
FROM staging.stg_loan_master;