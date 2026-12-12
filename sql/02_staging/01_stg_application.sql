
CREATE SCHEMA IF NOT EXISTS staging;

CREATE OR REPLACE VIEW staging.stg_application AS
WITH base AS (
    -- Step 1: pick columns and apply the cleaning rules from the data dictionary
    SELECT
        sk_id_curr,
        target,
        name_contract_type,
        NULLIF(code_gender, 'XNA')         AS code_gender,    -- 4 'XNA' rows -> NULL
        amt_income_total,
        amt_credit,
        amt_annuity,
        amt_goods_price,
        name_income_type,
        name_education_type,
        name_family_status,
        name_housing_type,
        occupation_type,
        organization_type,
        region_rating_client_w_city,
        ext_source_1,
        ext_source_2,
        ext_source_3,
        days_birth,
        NULLIF(days_employed, 365243)      AS days_employed   -- 55,374 sentinel rows -> NULL
    FROM raw.application_train
)
-- Step 2: add derived columns using the cleaned values above
SELECT
    base.*,
    ROUND(ABS(days_birth) / 365.25, 1)                         AS age_years,
    ROUND(ABS(days_employed) / 365.25, 1)                      AS years_employed,
    -- BRD formulas (Section 5); NULLIF guards against divide-by-zero
    ROUND(((amt_annuity * 12) / NULLIF(amt_income_total, 0))::numeric, 4) AS annuity_to_income,
    ROUND((amt_credit / NULLIF(amt_income_total, 0))::numeric, 4)         AS credit_to_income,
    -- Outlier flagged, not removed (3 rows > 10M)
    (amt_income_total > 10000000)                              AS is_extreme_income_outlier,
    -- Cut-offs are my assumption; median income is 147,150
    CASE
        WHEN amt_income_total <  100000 THEN '1. Low (<100k)'
        WHEN amt_income_total <  150000 THEN '2. Lower-mid (100-150k)'
        WHEN amt_income_total <  250000 THEN '3. Upper-mid (150-250k)'
        ELSE                                 '4. High (250k+)'
    END                                                        AS income_tier,
    CASE
        WHEN ABS(days_birth) / 365.25 < 30 THEN '1. Under 30'
        WHEN ABS(days_birth) / 365.25 < 40 THEN '2. 30-39'
        WHEN ABS(days_birth) / 365.25 < 50 THEN '3. 40-49'
        WHEN ABS(days_birth) / 365.25 < 60 THEN '4. 50-59'
        ELSE                                    '5. 60+'
    END                                                        AS age_band
FROM base;