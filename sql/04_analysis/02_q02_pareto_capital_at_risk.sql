
-- To test another dimension, swap occupation_type for organization_type.
WITH seg AS (
    SELECT COALESCE(occupation_type, 'Unknown') AS segment,
           COUNT(*)    AS loans,
           SUM(target) AS defaults,
           SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)::numeric AS capital_at_risk
    FROM staging.stg_loan_master
    GROUP BY 1
)
SELECT segment, loans,
       ROUND(100.0 * defaults / loans, 2)                          AS default_rate_pct,
       ROUND(100.0 * loans / SUM(loans) OVER (), 2)                AS pct_of_loans,
       ROUND(100.0 * capital_at_risk / SUM(capital_at_risk) OVER (), 2) AS pct_of_capital_at_risk,
       ROUND(100.0 * SUM(capital_at_risk) OVER (ORDER BY capital_at_risk DESC
                                                ROWS UNBOUNDED PRECEDING)
                   / SUM(capital_at_risk) OVER (), 2)              AS cumulative_pct_capital_at_risk
FROM seg
ORDER BY capital_at_risk DESC;