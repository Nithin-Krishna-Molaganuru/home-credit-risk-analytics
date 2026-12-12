-- Every loan here was later approved and disbursed,
-- so this shows how prior refusals/cancellations relate to later default.
WITH seg AS (
    SELECT 'Prior refusals' AS dimension,
           CASE WHEN NOT has_prev_history      THEN 'No previous applications'
                WHEN prev_refused_count = 0    THEN '0 refused'
                WHEN prev_refused_count = 1    THEN '1 refused'
                WHEN prev_refused_count = 2    THEN '2 refused'
                ELSE                                '3+ refused' END AS segment,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Prior cancellations',
           CASE WHEN NOT has_prev_history        THEN 'No previous applications'
                WHEN prev_canceled_count = 0     THEN '0 canceled'
                WHEN prev_canceled_count = 1     THEN '1 canceled'
                ELSE                                  '2+ canceled' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Prior approvals',
           CASE WHEN NOT has_prev_history        THEN 'No previous applications'
                WHEN prev_approved_count = 0     THEN '0 approved'
                WHEN prev_approved_count <= 2    THEN '1-2 approved'
                ELSE                                  '3+ approved' END,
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