-- Star schema: 1 fact + 7 dimensions.
CREATE SCHEMA IF NOT EXISTS reporting;

CREATE OR REPLACE VIEW reporting.fact_loan AS
WITH f AS (
    SELECT
        m.sk_id_curr,
        m.target,
        m.amt_credit,
        m.amt_income_total,
        m.amt_annuity,
        m.amt_goods_price,
        CASE WHEN m.target = 1 THEN m.amt_credit ELSE 0 END               AS capital_at_risk,
        m.annuity_to_income                                               AS annuity_to_income_brd,  -- BRD formula (x12)
        ROUND((m.amt_annuity / NULLIF(m.amt_income_total, 0))::numeric, 4) AS annuity_to_income_raw, -- no x12
        m.credit_to_income,
        m.is_extreme_income_outlier,

        -- dimension attributes
        m.name_contract_type,
        m.income_tier,
        m.age_band,
        CASE WHEN m.years_employed IS NULL THEN '0. Not recorded (pensioner/unemployed)'
             WHEN m.years_employed <  2    THEN '1. Under 2 yrs'
             WHEN m.years_employed <  5    THEN '2. 2-5 yrs'
             WHEN m.years_employed < 10    THEN '3. 5-10 yrs'
             ELSE                               '4. 10+ yrs' END            AS tenure_band,
        COALESCE(m.occupation_type, 'Unknown')                            AS occupation_type,
        m.name_income_type,
        m.name_education_type,

        -- risk bands (same logic as the Stage 4 queries)
        CASE WHEN NOT m.has_bureau_history    THEN 'No bureau history'
             WHEN m.bureau_active_count = 0   THEN '0 active'
             WHEN m.bureau_active_count <= 2  THEN '1-2 active'
             ELSE                                  '3+ active' END            AS bureau_active_band,
        CASE WHEN NOT m.has_bureau_history    THEN 'No bureau history'
             WHEN m.has_bureau_overdue        THEN 'Overdue record'
             ELSE                                  'No overdue record' END    AS bureau_overdue_band,
        CASE WHEN NOT m.has_bureau_history OR m.bureau_debt_ratio IS NULL THEN 'No bureau / n.a.'
             WHEN m.bureau_debt_ratio = 0     THEN '0 (no debt)'
             WHEN m.bureau_debt_ratio <= 0.5  THEN 'Up to 50%'
             WHEN m.bureau_debt_ratio <= 1    THEN '50-100%'
             ELSE                                  'Over 100%' END           AS bureau_debt_band,
        CASE WHEN NOT m.has_prev_history      THEN 'No previous applications'
             WHEN m.prev_refused_count = 0    THEN '0 refused'
             WHEN m.prev_refused_count = 1    THEN '1 refused'
             WHEN m.prev_refused_count = 2    THEN '2 refused'
             ELSE                                  '3+ refused' END           AS prior_refusal_band,
        CASE WHEN NOT m.has_installment_history THEN 'No installment history'
             WHEN m.inst_late_rate_pct = 0    THEN '0%'
             WHEN m.inst_late_rate_pct <= 10  THEN 'Up to 10%'
             WHEN m.inst_late_rate_pct <= 25  THEN '10-25%'
             ELSE                                  'Over 25%' END            AS late_rate_band,
        CASE WHEN NOT m.has_installment_history THEN 'No installment history'
             WHEN m.inst_underpaid_count > 0  THEN 'Has underpaid installment'
             ELSE                                  'Always paid in full' END  AS underpayment_band,
        CASE WHEN NOT m.has_installment_history THEN 'No installment history'
             WHEN m.inst_max_dpd = 0          THEN '0 days'
             WHEN m.inst_max_dpd <= 30        THEN '1-30 days'
             ELSE                                  '31+ days' END            AS max_dpd_band,

        -- BQ-06 flags (thresholds from the Stage 4 profile; missing history = flag not raised)
        COALESCE(m.has_bureau_overdue, false)                                    AS f_bureau_overdue,
        COALESCE(m.amt_annuity / NULLIF(m.amt_income_total, 0) >= 0.30, false)   AS f_high_burden,
        COALESCE(m.inst_late_rate_pct > 10, false)                               AS f_prior_late,

        -- history flags and raw aggregates, for DAX measures (sums, not averages of ratios)
        m.has_bureau_history, m.has_prev_history, m.has_installment_history, m.has_cc_history,
        m.bureau_loan_count, m.bureau_active_count, m.bureau_credit_sum, m.bureau_debt_sum,
        m.prev_app_count, m.prev_refused_count, m.prev_canceled_count,
        m.inst_count, m.inst_late_count, m.inst_underpaid_count, m.inst_avg_payment_coverage,
        m.inst_paid_sum, m.inst_scheduled_sum,
        m.cc_avg_utilization
    FROM staging.stg_loan_master m
)
SELECT f.*,
       (f.f_bureau_overdue::int + f.f_high_burden::int + f.f_prior_late::int) AS flags_hit
FROM f;

-- Dimensions: one row per distinct label, with a sort order for Power BI
CREATE OR REPLACE VIEW reporting.dim_contract_type AS
SELECT name_contract_type, ROW_NUMBER() OVER (ORDER BY name_contract_type) AS sort_order
FROM (SELECT DISTINCT name_contract_type FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_income_tier AS
SELECT income_tier, ROW_NUMBER() OVER (ORDER BY income_tier) AS sort_order
FROM (SELECT DISTINCT income_tier FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_age_band AS
SELECT age_band, ROW_NUMBER() OVER (ORDER BY age_band) AS sort_order
FROM (SELECT DISTINCT age_band FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_tenure_band AS
SELECT tenure_band, ROW_NUMBER() OVER (ORDER BY tenure_band) AS sort_order
FROM (SELECT DISTINCT tenure_band FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_occupation AS
SELECT occupation_type, ROW_NUMBER() OVER (ORDER BY occupation_type) AS sort_order
FROM (SELECT DISTINCT occupation_type FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_income_type AS
SELECT name_income_type, ROW_NUMBER() OVER (ORDER BY name_income_type) AS sort_order
FROM (SELECT DISTINCT name_income_type FROM reporting.fact_loan) t;

CREATE OR REPLACE VIEW reporting.dim_education AS
SELECT name_education_type, ROW_NUMBER() OVER (ORDER BY name_education_type) AS sort_order
FROM (SELECT DISTINCT name_education_type FROM reporting.fact_loan) t;