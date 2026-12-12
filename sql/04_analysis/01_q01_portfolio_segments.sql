
WITH seg AS (
    SELECT 'Contract type' AS dimension, name_contract_type AS segment, target, amt_credit
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Income tier', income_tier, target, amt_credit FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Age band', age_band, target, amt_credit FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Employment tenure',
           CASE WHEN years_employed IS NULL THEN '0. Not recorded (pensioner/unemployed)'
                WHEN years_employed <  2    THEN '1. Under 2 yrs'
                WHEN years_employed <  5    THEN '2. 2-5 yrs'
                WHEN years_employed < 10    THEN '3. 5-10 yrs'
                ELSE                             '4. 10+ yrs' END,
           target, amt_credit
    FROM staging.stg_loan_master
)
SELECT dimension, segment,
       COUNT(*)                                                          AS loans,
       SUM(target)                                                       AS defaults,
       ROUND(100.0 * SUM(target) / COUNT(*), 2)                          AS default_rate_pct,
       SUM(amt_credit)::numeric(20,2)                                    AS credit_exposure,
       SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)::numeric(20,2) AS capital_at_risk,
       SUM(COUNT(*)) OVER (PARTITION BY dimension)                       AS dimension_total
FROM seg
GROUP BY dimension, segment
ORDER BY dimension, segment;