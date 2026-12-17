-- Load cleaned Parquet parts from ingestion/out via internal stage.
-- PUT file://.../out/part_d_*.parquet @PART_D_ANALYTICS.RAW.PART_D_STAGE;
CREATE STAGE IF NOT EXISTS PART_D_ANALYTICS.RAW.PART_D_STAGE
  FILE_FORMAT = (TYPE = PARQUET);

COPY INTO PART_D_ANALYTICS.RAW.PART_D_PRESCRIBERS
  (prescriber_npi, prescriber_last_name, prescriber_first_name,
   prescriber_specialty, prescriber_state, brand_name, generic_name,
   total_claims, total_beneficiaries, total_drug_cost, data_year)
FROM @PART_D_ANALYTICS.RAW.PART_D_STAGE
MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE
ON_ERROR = 'ABORT_STATEMENT';

-- Reconciliation checkpoint: record these numbers in docs/FINDINGS.md
SELECT data_year,
       COUNT(*)              AS row_count,
       SUM(total_claims)     AS total_claims,
       SUM(total_drug_cost)  AS total_drug_cost
FROM PART_D_ANALYTICS.RAW.PART_D_PRESCRIBERS
GROUP BY data_year
ORDER BY data_year;
