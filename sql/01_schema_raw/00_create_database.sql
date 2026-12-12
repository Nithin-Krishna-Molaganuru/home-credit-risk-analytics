-- =============================================================================
-- Stage 2: Create Dedicated Project Database
-- Run once against default 'postgres' database via psql:
--   psql -h localhost -p 5432 -U postgres -d postgres -f sql/00_create_database.sql
-- =============================================================================

SELECT 'CREATE DATABASE credit_risk_analytics'
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = 'credit_risk_analytics'
)\gexec
