-- DPD uses the positive-only version from the staging view.
WITH seg AS (
    SELECT 'Any late installment' AS dimension,
           CASE WHEN NOT has_installment_history THEN 'No installment history'
                WHEN inst_late_count > 0         THEN 'Has late installment (DPD>0)'
                ELSE                                  'Never late' END AS segment,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Late installment rate',
           CASE WHEN NOT has_installment_history THEN 'No installment history'
                WHEN inst_late_rate_pct = 0      THEN '0%'
                WHEN inst_late_rate_pct <= 10    THEN 'Up to 10%'
                WHEN inst_late_rate_pct <= 25    THEN '10-25%'
                ELSE                                  'Over 25%' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Underpayment',
           CASE WHEN NOT has_installment_history THEN 'No installment history'
                WHEN inst_underpaid_count > 0    THEN 'Has underpaid installment'
                ELSE                                  'Always paid in full' END,
           target
    FROM staging.stg_loan_master
    UNION ALL
    SELECT 'Max days past due',
           CASE WHEN NOT has_installment_history THEN 'No installment history'
                WHEN inst_max_dpd = 0            THEN '0 days'
                WHEN inst_max_dpd <= 30          THEN '1-30 days'
                ELSE                                  '31+ days' END,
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