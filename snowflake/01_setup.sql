-- Medicare Part D Analytics Platform — Snowflake setup
CREATE DATABASE IF NOT EXISTS PART_D_ANALYTICS;
CREATE SCHEMA IF NOT EXISTS PART_D_ANALYTICS.RAW;
CREATE SCHEMA IF NOT EXISTS PART_D_ANALYTICS.STAGING;
CREATE SCHEMA IF NOT EXISTS PART_D_ANALYTICS.MARTS;

CREATE TABLE IF NOT EXISTS PART_D_ANALYTICS.RAW.PART_D_PRESCRIBERS (
    prescriber_npi        VARCHAR,
    prescriber_last_name  VARCHAR,
    prescriber_first_name VARCHAR,
    prescriber_specialty  VARCHAR,
    prescriber_state      VARCHAR,
    brand_name            VARCHAR,
    generic_name          VARCHAR,
    total_claims          NUMBER,
    total_beneficiaries   NUMBER,
    total_drug_cost       NUMBER(18,2),
    data_year             NUMBER,
    _loaded_at            TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
);
