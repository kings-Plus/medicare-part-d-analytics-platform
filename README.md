# Medicare Part D Analytics Platform

End-to-end analytics project by **George Alwanga** — Senior Data Analyst & Analytics Engineer.
Public CMS Medicare Part D provider-and-drug data, modeled for executive KPI reporting.

## Business questions
1. Where is Part D drug spend concentrated — by state, specialty and drug?
2. How is spend growing year over year, and what drives it: volume, cost per claim, or mix?
3. Brand vs generic: where is generic adoption low and spend per claim high?
4. Which providers/specialties are statistical outliers on cost per claim?

## Architecture
CMS public CSV → Python/pandas chunked ingestion → Snowflake RAW → dbt staging → intermediate → marts (star schema) → Tableau Public dashboards.

## Status (2023 data year, loaded and verified)
- **26,794,878** prescriber × drug rows in `PART_D_ANALYTICS.RAW.PART_D_PRESCRIBERS`
- **1,393,568,104** total claims · **$212.69B** gross drug cost
- **1,104,162** prescribers · **3,027** brand names
- 14,757,509 suppressed beneficiary counts handled as null (CMS `*` suppression), zero rows rejected
- Snowflake counts reconciled exactly to the ingestion output; dbt models and tests are next, then Tableau Public

## Stack
Python · pandas · Snowflake SQL · dbt (tests, docs, lineage) · Tableau Public · Git

## Models
- `stg_part_d_prescribers` — typed, renamed, deduplicated staging
- `int_provider_drug_year` — provider × drug × year grain
- `fct_prescriptions` — fact: claims, beneficiaries, total drug cost, cost per claim
- `dim_provider`, `dim_drug`, `dim_geography` — conformed dimensions
- `mart_spend_by_state_year`, `mart_spend_by_specialty_year`, `mart_brand_generic_mix`

## Data quality
dbt tests: not_null / unique on keys, relationships fact→dims, accepted values on brand/generic flag, source freshness. Reconciliation: mart totals tie back to RAW row counts and total drug cost.

## Dashboards (Tableau Public)
1. Executive KPI overview — total spend, claims, cost per claim, YoY growth
2. Geographic spend — state map + ranked table
3. Provider & specialty drill-down — outliers, brand/generic mix

## Notes
Public, aggregated CMS data only — no PHI. Findings describe the public dataset, not any employer's data.
