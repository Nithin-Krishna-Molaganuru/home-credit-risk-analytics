-- =============================================================================
-- Stage 2: Schema Creation & Bulk CSV Load (PostgreSQL 16)
-- Database: credit_risk_analytics
-- Run from project root via psql:
--   psql -h localhost -p 5432 -U postgres -d credit_risk_analytics -f sql/01_schema_and_load.sql
-- Note: Uses \copy (psql client-side copy) to avoid Windows OneDrive service
--       folder permission issues. Run in psql, not DBeaver SQL editor.
-- =============================================================================

\set ON_ERROR_STOP on
\timing on

-- 1. Create layered analytics schemas (Medallion / Corporate Architecture)
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;
CREATE SCHEMA IF NOT EXISTS mart;

-- 2. Drop and recreate raw tables cleanly (idempotent reload)
-- Source: data/raw/application_train.csv (307,511 rows, 122 columns)
DROP TABLE IF EXISTS raw.application_train CASCADE;
CREATE TABLE raw.application_train (
    sk_id_curr                          INTEGER,
    target                              INTEGER,
    name_contract_type                  VARCHAR(32),
    code_gender                         VARCHAR(32),
    flag_own_car                        VARCHAR(32),
    flag_own_realty                     VARCHAR(32),
    cnt_children                        INTEGER,
    amt_income_total                    DOUBLE PRECISION,
    amt_credit                          DOUBLE PRECISION,
    amt_annuity                         DOUBLE PRECISION,
    amt_goods_price                     DOUBLE PRECISION,
    name_type_suite                     VARCHAR(32),
    name_income_type                    VARCHAR(36),
    name_education_type                 VARCHAR(45),
    name_family_status                  VARCHAR(36),
    name_housing_type                   VARCHAR(35),
    region_population_relative          DOUBLE PRECISION,
    days_birth                          INTEGER,
    days_employed                       INTEGER,
    days_registration                   DOUBLE PRECISION,
    days_id_publish                     INTEGER,
    own_car_age                         DOUBLE PRECISION,
    flag_mobil                          INTEGER,
    flag_emp_phone                      INTEGER,
    flag_work_phone                     INTEGER,
    flag_cont_mobile                    INTEGER,
    flag_phone                          INTEGER,
    flag_email                          INTEGER,
    occupation_type                     VARCHAR(37),
    cnt_fam_members                     DOUBLE PRECISION,
    region_rating_client                INTEGER,
    region_rating_client_w_city         INTEGER,
    weekday_appr_process_start          VARCHAR(32),
    hour_appr_process_start             INTEGER,
    reg_region_not_live_region          INTEGER,
    reg_region_not_work_region          INTEGER,
    live_region_not_work_region         INTEGER,
    reg_city_not_live_city              INTEGER,
    reg_city_not_work_city              INTEGER,
    live_city_not_work_city             INTEGER,
    organization_type                   VARCHAR(38),
    ext_source_1                        DOUBLE PRECISION,
    ext_source_2                        DOUBLE PRECISION,
    ext_source_3                        DOUBLE PRECISION,
    apartments_avg                      DOUBLE PRECISION,
    basementarea_avg                    DOUBLE PRECISION,
    years_beginexpluatation_avg         DOUBLE PRECISION,
    years_build_avg                     DOUBLE PRECISION,
    commonarea_avg                      DOUBLE PRECISION,
    elevators_avg                       DOUBLE PRECISION,
    entrances_avg                       DOUBLE PRECISION,
    floorsmax_avg                       DOUBLE PRECISION,
    floorsmin_avg                       DOUBLE PRECISION,
    landarea_avg                        DOUBLE PRECISION,
    livingapartments_avg                DOUBLE PRECISION,
    livingarea_avg                      DOUBLE PRECISION,
    nonlivingapartments_avg             DOUBLE PRECISION,
    nonlivingarea_avg                   DOUBLE PRECISION,
    apartments_mode                     DOUBLE PRECISION,
    basementarea_mode                   DOUBLE PRECISION,
    years_beginexpluatation_mode        DOUBLE PRECISION,
    years_build_mode                    DOUBLE PRECISION,
    commonarea_mode                     DOUBLE PRECISION,
    elevators_mode                      DOUBLE PRECISION,
    entrances_mode                      DOUBLE PRECISION,
    floorsmax_mode                      DOUBLE PRECISION,
    floorsmin_mode                      DOUBLE PRECISION,
    landarea_mode                       DOUBLE PRECISION,
    livingapartments_mode               DOUBLE PRECISION,
    livingarea_mode                     DOUBLE PRECISION,
    nonlivingapartments_mode            DOUBLE PRECISION,
    nonlivingarea_mode                  DOUBLE PRECISION,
    apartments_medi                     DOUBLE PRECISION,
    basementarea_medi                   DOUBLE PRECISION,
    years_beginexpluatation_medi        DOUBLE PRECISION,
    years_build_medi                    DOUBLE PRECISION,
    commonarea_medi                     DOUBLE PRECISION,
    elevators_medi                      DOUBLE PRECISION,
    entrances_medi                      DOUBLE PRECISION,
    floorsmax_medi                      DOUBLE PRECISION,
    floorsmin_medi                      DOUBLE PRECISION,
    landarea_medi                       DOUBLE PRECISION,
    livingapartments_medi               DOUBLE PRECISION,
    livingarea_medi                     DOUBLE PRECISION,
    nonlivingapartments_medi            DOUBLE PRECISION,
    nonlivingarea_medi                  DOUBLE PRECISION,
    fondkapremont_mode                  VARCHAR(37),
    housetype_mode                      VARCHAR(32),
    totalarea_mode                      DOUBLE PRECISION,
    wallsmaterial_mode                  VARCHAR(32),
    emergencystate_mode                 VARCHAR(32),
    obs_30_cnt_social_circle            DOUBLE PRECISION,
    def_30_cnt_social_circle            DOUBLE PRECISION,
    obs_60_cnt_social_circle            DOUBLE PRECISION,
    def_60_cnt_social_circle            DOUBLE PRECISION,
    days_last_phone_change              DOUBLE PRECISION,
    flag_document_2                     INTEGER,
    flag_document_3                     INTEGER,
    flag_document_4                     INTEGER,
    flag_document_5                     INTEGER,
    flag_document_6                     INTEGER,
    flag_document_7                     INTEGER,
    flag_document_8                     INTEGER,
    flag_document_9                     INTEGER,
    flag_document_10                    INTEGER,
    flag_document_11                    INTEGER,
    flag_document_12                    INTEGER,
    flag_document_13                    INTEGER,
    flag_document_14                    INTEGER,
    flag_document_15                    INTEGER,
    flag_document_16                    INTEGER,
    flag_document_17                    INTEGER,
    flag_document_18                    INTEGER,
    flag_document_19                    INTEGER,
    flag_document_20                    INTEGER,
    flag_document_21                    INTEGER,
    amt_req_credit_bureau_hour          DOUBLE PRECISION,
    amt_req_credit_bureau_day           DOUBLE PRECISION,
    amt_req_credit_bureau_week          DOUBLE PRECISION,
    amt_req_credit_bureau_mon           DOUBLE PRECISION,
    amt_req_credit_bureau_qrt           DOUBLE PRECISION,
    amt_req_credit_bureau_year          DOUBLE PRECISION
);

-- Source: data/raw/bureau.csv (1,716,428 rows, 17 columns)
DROP TABLE IF EXISTS raw.bureau CASCADE;
CREATE TABLE raw.bureau (
    sk_id_curr                          INTEGER,
    sk_id_bureau                        INTEGER,
    credit_active                       VARCHAR(32),
    credit_currency                     VARCHAR(32),
    days_credit                         INTEGER,
    credit_day_overdue                  INTEGER,
    days_credit_enddate                 DOUBLE PRECISION,
    days_enddate_fact                   DOUBLE PRECISION,
    amt_credit_max_overdue              DOUBLE PRECISION,
    cnt_credit_prolong                  INTEGER,
    amt_credit_sum                      DOUBLE PRECISION,
    amt_credit_sum_debt                 DOUBLE PRECISION,
    amt_credit_sum_limit                DOUBLE PRECISION,
    amt_credit_sum_overdue              DOUBLE PRECISION,
    credit_type                         VARCHAR(60),
    days_credit_update                  INTEGER,
    amt_annuity                         DOUBLE PRECISION
);

-- Source: data/raw/bureau_balance.csv (27,299,925 rows, 3 columns)
DROP TABLE IF EXISTS raw.bureau_balance CASCADE;
CREATE TABLE raw.bureau_balance (
    sk_id_bureau                        INTEGER,
    months_balance                      INTEGER,
    status                              VARCHAR(32)
);

-- Source: data/raw/previous_application.csv (1,670,214 rows, 37 columns)
DROP TABLE IF EXISTS raw.previous_application CASCADE;
CREATE TABLE raw.previous_application (
    sk_id_prev                          INTEGER,
    sk_id_curr                          INTEGER,
    name_contract_type                  VARCHAR(32),
    amt_annuity                         DOUBLE PRECISION,
    amt_application                     DOUBLE PRECISION,
    amt_credit                          DOUBLE PRECISION,
    amt_down_payment                    DOUBLE PRECISION,
    amt_goods_price                     DOUBLE PRECISION,
    weekday_appr_process_start          VARCHAR(32),
    hour_appr_process_start             INTEGER,
    flag_last_appl_per_contract         VARCHAR(32),
    nflag_last_appl_in_day              INTEGER,
    rate_down_payment                   DOUBLE PRECISION,
    rate_interest_primary               DOUBLE PRECISION,
    rate_interest_privileged            DOUBLE PRECISION,
    name_cash_loan_purpose              VARCHAR(48),
    name_contract_status                VARCHAR(32),
    days_decision                       INTEGER,
    name_payment_type                   VARCHAR(57),
    code_reject_reason                  VARCHAR(32),
    name_type_suite                     VARCHAR(32),
    name_client_type                    VARCHAR(32),
    name_goods_category                 VARCHAR(40),
    name_portfolio                      VARCHAR(32),
    name_product_type                   VARCHAR(32),
    channel_type                        VARCHAR(42),
    sellerplace_area                    INTEGER,
    name_seller_industry                VARCHAR(36),
    cnt_payment                         DOUBLE PRECISION,
    name_yield_group                    VARCHAR(32),
    product_combination                 VARCHAR(46),
    days_first_drawing                  DOUBLE PRECISION,
    days_first_due                      DOUBLE PRECISION,
    days_last_due_1st_version           DOUBLE PRECISION,
    days_last_due                       DOUBLE PRECISION,
    days_termination                    DOUBLE PRECISION,
    nflag_insured_on_approval           DOUBLE PRECISION
);

-- Source: data/raw/POS_CASH_balance.csv (10,001,358 rows, 8 columns)
DROP TABLE IF EXISTS raw.pos_cash_balance CASCADE;
CREATE TABLE raw.pos_cash_balance (
    sk_id_prev                          INTEGER,
    sk_id_curr                          INTEGER,
    months_balance                      INTEGER,
    cnt_instalment                      DOUBLE PRECISION,
    cnt_instalment_future               DOUBLE PRECISION,
    name_contract_status                VARCHAR(37),
    sk_dpd                              INTEGER,
    sk_dpd_def                          INTEGER
);

-- Source: data/raw/credit_card_balance.csv (3,840,312 rows, 23 columns)
DROP TABLE IF EXISTS raw.credit_card_balance CASCADE;
CREATE TABLE raw.credit_card_balance (
    sk_id_prev                          INTEGER,
    sk_id_curr                          INTEGER,
    months_balance                      INTEGER,
    amt_balance                         DOUBLE PRECISION,
    amt_credit_limit_actual             INTEGER,
    amt_drawings_atm_current            DOUBLE PRECISION,
    amt_drawings_current                DOUBLE PRECISION,
    amt_drawings_other_current          DOUBLE PRECISION,
    amt_drawings_pos_current            DOUBLE PRECISION,
    amt_inst_min_regularity             DOUBLE PRECISION,
    amt_payment_current                 DOUBLE PRECISION,
    amt_payment_total_current           DOUBLE PRECISION,
    amt_receivable_principal            DOUBLE PRECISION,
    amt_recivable                       DOUBLE PRECISION,
    amt_total_receivable                DOUBLE PRECISION,
    cnt_drawings_atm_current            DOUBLE PRECISION,
    cnt_drawings_current                INTEGER,
    cnt_drawings_other_current          DOUBLE PRECISION,
    cnt_drawings_pos_current            DOUBLE PRECISION,
    cnt_instalment_mature_cum           DOUBLE PRECISION,
    name_contract_status                VARCHAR(32),
    sk_dpd                              INTEGER,
    sk_dpd_def                          INTEGER
);

-- Source: data/raw/installments_payments.csv (13,605,401 rows, 8 columns)
DROP TABLE IF EXISTS raw.installments_payments CASCADE;
CREATE TABLE raw.installments_payments (
    sk_id_prev                          INTEGER,
    sk_id_curr                          INTEGER,
    num_instalment_version              DOUBLE PRECISION,
    num_instalment_number               INTEGER,
    days_instalment                     DOUBLE PRECISION,
    days_entry_payment                  DOUBLE PRECISION,
    amt_instalment                      DOUBLE PRECISION,
    amt_payment                         DOUBLE PRECISION
);

-- 3. Bulk load raw CSVs using client-side \copy (run from repository root)
\echo 'Loading raw.application_train from data/raw/application_train.csv...'
\copy raw.application_train FROM 'data/raw/application_train.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.bureau from data/raw/bureau.csv...'
\copy raw.bureau FROM 'data/raw/bureau.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.bureau_balance from data/raw/bureau_balance.csv...'
\copy raw.bureau_balance FROM 'data/raw/bureau_balance.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.previous_application from data/raw/previous_application.csv...'
\copy raw.previous_application FROM 'data/raw/previous_application.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.pos_cash_balance from data/raw/POS_CASH_balance.csv...'
\copy raw.pos_cash_balance FROM 'data/raw/POS_CASH_balance.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.credit_card_balance from data/raw/credit_card_balance.csv...'
\copy raw.credit_card_balance FROM 'data/raw/credit_card_balance.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

\echo 'Loading raw.installments_payments from data/raw/installments_payments.csv...'
\copy raw.installments_payments FROM 'data/raw/installments_payments.csv' WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8')

-- 4. Add Primary Keys AFTER bulk load (maximizes load speed)
\echo 'Adding primary keys...'
ALTER TABLE raw.application_train    ADD CONSTRAINT pk_raw_application_train    PRIMARY KEY (sk_id_curr);
ALTER TABLE raw.bureau               ADD CONSTRAINT pk_raw_bureau               PRIMARY KEY (sk_id_bureau);
ALTER TABLE raw.previous_application ADD CONSTRAINT pk_raw_previous_application PRIMARY KEY (sk_id_prev);

-- 5. Add B-tree indexes on join keys AFTER bulk load
-- Note: Child tables also contain unlabeled test-set SK_ID_CURR rows, so we index
--       join keys rather than enforcing strict FKs on raw tables.
\echo 'Creating join indexes...'
CREATE INDEX idx_raw_bureau_curr               ON raw.bureau (sk_id_curr);
CREATE INDEX idx_raw_bureau_balance_bureau     ON raw.bureau_balance (sk_id_bureau);
CREATE INDEX idx_raw_prev_app_curr             ON raw.previous_application (sk_id_curr);
CREATE INDEX idx_raw_pos_cash_curr             ON raw.pos_cash_balance (sk_id_curr);
CREATE INDEX idx_raw_pos_cash_prev             ON raw.pos_cash_balance (sk_id_prev);
CREATE INDEX idx_raw_cc_balance_curr           ON raw.credit_card_balance (sk_id_curr);
CREATE INDEX idx_raw_cc_balance_prev           ON raw.credit_card_balance (sk_id_prev);
CREATE INDEX idx_raw_installments_curr         ON raw.installments_payments (sk_id_curr);
CREATE INDEX idx_raw_installments_prev         ON raw.installments_payments (sk_id_prev);

-- 6. Update PostgreSQL planner statistics
\echo 'Running ANALYZE on all raw tables...'
ANALYZE raw.application_train;
ANALYZE raw.bureau;
ANALYZE raw.bureau_balance;
ANALYZE raw.previous_application;
ANALYZE raw.pos_cash_balance;
ANALYZE raw.credit_card_balance;
ANALYZE raw.installments_payments;

\echo 'Stage 2 raw schema creation and load complete!'
