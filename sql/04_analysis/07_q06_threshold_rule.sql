-- Burden uses annuity/income WITHOUT x12 (see docs deviation note).
WITH flagged AS (
    SELECT sk_id_curr, target, amt_credit,
           COALESCE(has_bureau_overdue, false)                              AS f_bureau_overdue,
           COALESCE(amt_annuity / NULLIF(amt_income_total, 0) >= 0.30, false) AS f_high_burden,
           COALESCE(inst_late_rate_pct > 10, false)                         AS f_prior_late
    FROM staging.stg_loan_master
),
scored AS (
    SELECT *, (f_bureau_overdue::int + f_high_burden::int + f_prior_late::int) AS flags_hit
    FROM flagged
)
SELECT flags_hit,
       COUNT(*)                                              AS loans,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)    AS pct_of_loans,
       SUM(target)                                           AS defaults,
       ROUND(100.0 * SUM(target) / COUNT(*), 2)              AS default_rate_pct,
       ROUND((SUM(target)::numeric / COUNT(*)) /
             ((SUM(SUM(target)) OVER ())::numeric / (SUM(COUNT(*)) OVER ())), 2) AS risk_index,
       SUM(CASE WHEN target = 1 THEN amt_credit ELSE 0 END)::numeric(20,2) AS capital_at_risk,
       SUM(COUNT(*)) OVER ()                                 AS total_loans
FROM scored
GROUP BY flags_hit
ORDER BY flags_hit;

-- Which combinations drive it? (8 possible patterns)
WITH flagged AS (
    SELECT target,
           COALESCE(has_bureau_overdue, false)                              AS f_bureau_overdue,
           COALESCE(amt_annuity / NULLIF(amt_income_total, 0) >= 0.30, false) AS f_high_burden,
           COALESCE(inst_late_rate_pct > 10, false)                         AS f_prior_late
    FROM staging.stg_loan_master
)
SELECT f_bureau_overdue, f_high_burden, f_prior_late,
       COUNT(*)                                 AS loans,
       SUM(target)                              AS defaults,
       ROUND(100.0 * SUM(target) / COUNT(*), 2) AS default_rate_pct
FROM flagged
GROUP BY 1, 2, 3
ORDER BY default_rate_pct DESC;