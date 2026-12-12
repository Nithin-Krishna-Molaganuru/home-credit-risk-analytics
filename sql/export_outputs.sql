-- Re-runs every analysis and check file, saving each result to reports/query_outputs/.
-- Run from the repo root (paths are relative):
--   psql -d credit_risk_analytics -f sql/export_outputs.sql
\set ON_ERROR_STOP on

-- Analysis queries (BQ-01 to BQ-06)
\o reports/query_outputs/01_q01_portfolio_segments_output.txt
\i sql/04_analysis/01_q01_portfolio_segments.sql
\o reports/query_outputs/02_q02_pareto_capital_at_risk_output.txt
\i sql/04_analysis/02_q02_pareto_capital_at_risk.sql
\o reports/query_outputs/03_q03_bureau_risk_output.txt
\i sql/04_analysis/03_q03_bureau_risk.sql
\o reports/query_outputs/04_q04_repayment_behaviour_output.txt
\i sql/04_analysis/04_q04_repayment_behaviour.sql
\o reports/query_outputs/05_q05_previous_applications_output.txt
\i sql/04_analysis/05_q05_previous_applications.sql
\o reports/query_outputs/06_q06a_threshold_profile_output.txt
\i sql/04_analysis/06_q06a_threshold_profile.sql
\o reports/query_outputs/07_q06_threshold_rule_output.txt
\i sql/04_analysis/07_q06_threshold_rule.sql

-- Data quality and reconciliation checks
\o reports/query_outputs/01_check_stg_application_output.txt
\i sql/03_data_quality/01_check_stg_application.sql
\o reports/query_outputs/02_check_child_views_output.txt
\i sql/03_data_quality/02_check_child_views.sql
\o reports/query_outputs/03_check_loan_master_output.txt
\i sql/03_data_quality/03_check_loan_master.sql
\o reports/query_outputs/04_check_reporting_output.txt
\i sql/03_data_quality/04_check_reporting.sql

-- Stop redirecting; back to the screen
\o
\echo 'Done: outputs saved in reports/query_outputs/'