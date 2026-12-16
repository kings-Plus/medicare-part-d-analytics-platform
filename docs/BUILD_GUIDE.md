# Build guide — step by step

## Step 1 — Get the data (Day 1)
- CMS data portal: search "Medicare Part D Prescribers by Provider and Drug".
- Download one recent year CSV (start with one year; add a second year later for YoY).
- Note the data dictionary: prescriber NPI, specialty, state, drug name, brand/generic, total claims, total beneficiaries, total drug cost.
- Checkpoint: file opens, row count noted, columns match dictionary.

## Step 2 — Ingestion (Day 1-2)
- Run `ingestion/load_part_d.py` — chunked pandas read, type casting, writes Parquet/CSV parts ready for Snowflake COPY INTO (or loads via Snowflake connector if configured).
- Checkpoint: row count in = row count out; rejected rows logged, not silently dropped.

## Step 3 — Snowflake RAW (Day 2)
- Run `snowflake/01_setup.sql` then `02_load_raw.sql`.
- Checkpoint: RAW table row count and SUM(total_drug_cost) recorded for reconciliation.

## Step 4 — dbt staging + intermediate (Day 3-4)
- `dbt/models/staging/stg_part_d_prescribers.sql`, `dbt/models/intermediate/int_provider_drug_year.sql`
- Run `dbt build --select staging intermediate` and `dbt test`.
- Checkpoint: tests pass; grain provider×drug×year is unique.

## Step 5 — Marts / star schema (Day 5-6)
- Fact + dims + three marts in `dbt/models/marts/`.
- Checkpoint: mart spend totals reconcile to RAW; dbt docs lineage screenshot for README.

## Step 6 — Analysis (Day 7)
- Answer the four business questions in `docs/FINDINGS.md` with numbers from the marts.
- Checkpoint: every claim in FINDINGS traces to a query/model.

## Step 7 — Tableau Public (Day 8-9)
- Build the three dashboards per `tableau/DASHBOARD_SPEC.md` on mart extracts.
- Publish to Tableau Public; add links to README and LinkedIn Featured.
- Checkpoint: dashboards load publicly, filters work, KPI definitions match FINDINGS.

## Step 8 — Ship (Day 10)
- Push to GitHub, polish README, add architecture diagram + dashboard screenshots.
- Share: Tableau Public link + GitHub link with recruiters; add to resume Projects section.
