
CREATE OR REPLACE VIEW staging.stg_previous_agg AS
SELECT
    sk_id_curr,
    COUNT(*)                                                      AS prev_app_count,
    COUNT(*) FILTER (WHERE name_contract_status = 'Approved')     AS prev_approved_count,
    COUNT(*) FILTER (WHERE name_contract_status = 'Refused')      AS prev_refused_count,
    COUNT(*) FILTER (WHERE name_contract_status = 'Canceled')     AS prev_canceled_count,
    (COUNT(*) FILTER (WHERE name_contract_status = 'Refused') > 0) AS has_prev_refused
FROM raw.previous_application
WHERE sk_id_curr IN (SELECT sk_id_curr FROM raw.application_train)
GROUP BY sk_id_curr;