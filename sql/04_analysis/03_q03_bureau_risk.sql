-- Borrowers without bureau history get their own segment.
WITH seg AS (
    SELECT 'Bureau history' AS dimension,
           CASE WHEN has_bureau_history THEN 'Has bureau history' ELSE 'No bureau history' END AS segment,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Active bureau loans',
           CASE WHEN NOT has_bureau_history     THEN 'No bureau history'
                WHEN bureau_active_count = 0    THEN '0 active'
                WHEN bureau_active_count <= 2   THEN '1-2 active'
                ELSE                                 '3+ active' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Bureau overdue record',
           CASE WHEN NOT has_bureau_history THEN 'No bureau history'
                WHEN has_bureau_overdue     THEN 'Overdue record'
                ELSE                             'No overdue record' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Bureau debt ratio',
           CASE WHEN NOT has_bureau_history OR bureau_debt_ratio IS NULL THEN 'No bureau / n.a.'
                WHEN bureau_debt_ratio = 0   THEN '0 (no debt)'
                WHEN bureau_debt_ratio <= 0.5 THEN 'Up to 50%'
                WHEN bureau_debt_ratio <= 1   THEN '50-100%'
                ELSE                               'Over 100%' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Bureau debt vs income',
           CASE WHEN NOT has_bureau_history THEN 'No bureau history'
                WHEN bureau_debt_sum / NULLIF(amt_income_total, 0) < 0.5 THEN 'Under 0.5x income'
                WHEN bureau_debt_sum / NULLIF(amt_income_total, 0) < 1   THEN '0.5-1x income'
                ELSE                                                          '1x+ income' END,
           target
    FROM staging.stg_loan_master
)
SELECT dimension, segment,
       COUNT(*)                                     AS loans,
       SUM(target)                                  AS defaults,
       ROUND(100.0 * SUM(target) / COUNT(*), 2)     AS default_rate_pct,
       ROUND((SUM(target)::numeric / COUNT(*)) /
             ((SUM(SUM(target)) OVER (PARTITION BY dimension))::numeric /
              (SUM(COUNT(*)) OVER (PARTITION BY dimension))), 2) AS risk_index,
       SUM(COUNT(*)) OVER (PARTITION BY dimension)  AS dimension_total
FROM seg
GROUP BY dimension, segment
ORDER BY dimension, segment;