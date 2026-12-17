# Medicare Part D Analytics Platform

End-to-end analytics engineering project by **George Alwanga** — Senior Data Analyst & Analytics Engineer.

26.8M CMS Medicare Part D prescriber records ingested with Python, modeled in Snowflake with dbt (staging to star-schema marts, with tests), and visualized in Tableau Public.

**Dashboard:** [Medicare Part D 2023: Brand Drugs Drive 87.7% of Gross Spend](https://public.tableau.com/app/profile/george.alwanga/viz/MedicarePartD2023BrandDrugsDrive87_7ofGrossSpend/Dashboard1)

## Headline findings (2023)

- Brand drugs are **23.6% of claims but 87.7% of gross spend** — $186.5B of $212.7B, at **$566.46 per claim vs $24.58** for generics (~23x).
- **Eliquis** is the top drug at **$17.39B** (8.2% of all gross spend), more than double Ozempic ($8.54B). The top 10 drugs are $64.64B, 30.4% of spend — every one is a brand.
- Spend concentrates in **CA ($20.9B), NY ($17.6B), FL ($15.6B), TX ($14.9B)** and in primary-care specialties (Internal Medicine $34.0B, Nurse Practitioner $33.0B, Family Practice $29.5B). Hematology-Oncology is the cost-per-claim outlier at $2,151.76 vs $152.62 overall.

Full analysis with reconciliation: [docs/FINDINGS.md](docs/FINDINGS.md).

## Architecture

```
CMS public CSV (3.9GB, 2023)
  → Python/pandas chunked ingestion (200k-row chunks, Parquet)
  → Snowflake RAW.PART_D_PRESCRIBERS (staged COPY)
  → dbt staging → intermediate → marts (star schema)
  → Tableau Public dashboard
```

## Stack

Python · pandas · Parquet · Snowflake SQL · dbt (models, tests) · Tableau Public · Git

## Models (9, all passing, 5 dbt tests)

- `stg_part_d_prescribers` — typed, renamed staging with derived brand/generic flag
- `int_provider_drug_year` — provider × drug × year grain
- `fct_prescriptions` — fact: claims, beneficiaries, gross drug cost, cost per claim, coalesced surrogate key
- `dim_provider` (1,104,162), `dim_drug` (3,144), `dim_geography` (62) — conformed dimensions
- `mart_spend_by_state_year` (62 rows), `mart_spend_by_specialty_year` (176 rows), `mart_brand_generic_mix` (2 rows)

## Data quality and reconciliation

- RAW rows **26,794,878** — exactly the CMS published count. Fact and every mart reconcile to RAW exactly: **1,393,568,104 claims, $212,689,454,816.12 gross drug cost**.
- dbt tests: not-null/unique on keys, accepted values on brand/generic flag.
- Real data quirks handled, not dropped: 2 rows with null prescriber specialty (surrogate key coalesced so the not-null test passes without losing data); 14,757,509 rows with suppressed beneficiary counts in the source, loaded as null.

## Business questions

1. Where is Part D gross spend concentrated — by state, specialty and drug?
2. Brand vs generic: how large is the spend and cost-per-claim gap?
3. Which specialties are cost-per-claim outliers?
4. Year-over-year drivers (volume vs cost per claim vs mix) — next iteration, second year of data.

## Limitations

- Public, aggregated CMS data at provider-and-drug level only — no PHI, no patient-level records.
- Drug cost is **gross**, not net of manufacturer rebates or discounts, so brand spend share overstates net programme cost.
- One year (2023) loaded so far; small beneficiary counts are suppressed in the source.
- Brand/generic flag is derived from brand name vs generic name in the source file.

## About

George Alwanga — Senior Data Analyst & Analytics Engineer, Freehold, NJ.
[LinkedIn](https://www.linkedin.com/in/george-alwanga) · [Tableau Public](https://public.tableau.com/app/profile/george.alwanga/vizzes)
