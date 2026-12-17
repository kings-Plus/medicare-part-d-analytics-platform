# Findings — Medicare Part D Analytics Platform (2023)

Every number below traces to a dbt mart query in Snowflake (`PART_D_ANALYTICS.MARTS`) and reconciles to `RAW.PART_D_PRESCRIBERS`.

## Reconciliation

| Check | Value |
|---|---|
| RAW rows (2023) | 26,794,878 — exactly the CMS published count |
| Fact rows (`FCT_PRESCRIPTIONS`) | 26,794,878 |
| Total claims | 1,393,568,104 |
| Total drug cost (gross) | $212,689,454,816.12 |
| Distinct prescribers | 1,104,162 |
| Distinct brand names | 3,027 |
| Null prescription keys after coalesce fix | 0 |
| dbt build | 9 models, 5 tests, all passing |

Mart totals tie to RAW exactly: spend-by-state (62 rows), spend-by-specialty (176 rows) and brand/generic mix (2 rows) each sum to 1,393,568,104 claims and $212,689,454,816.12.

Data-quality notes found during the build:
- 2 rows have a null prescriber specialty (NPI 1558560169, WA, Cystadane; NPI 1033562053, CA, Naglazyme). They are kept, with the surrogate key coalesced so the not-null test passes without dropping data.
- 14,757,509 rows have suppressed beneficiary counts in the CMS source (`*`/`#`), loaded as null; 12,037,369 rows carry a beneficiary count.

## Answers

### 1. Brand vs generic is the headline
Source: `MART_BRAND_GENERIC_MIX`.

| Flag | Claims | Claim share | Gross spend | Spend share | Cost per claim |
|---|---|---|---|---|---|
| Brand | 329,279,236 | 23.6% | $186,524,435,759.71 | 87.7% | $566.46 |
| Generic | 1,064,288,868 | 76.4% | $26,165,019,056.41 | 12.3% | $24.58 |

Brand drugs are under a quarter of claims but nearly seven-eighths of gross spend, at about 23x the cost per claim of generics ($566.46 / $24.58).

### 2. Spend concentration by state
Source: `MART_SPEND_BY_STATE_YEAR`, ordered by total drug cost.

| State | Claims | Gross spend | Prescribers |
|---|---|---|---|
| CA | 124,548,116 | $20,904,139,511.65 | 110,430 |
| NY | 90,405,692 | $17,570,754,609.84 | 77,179 |
| FL | 108,136,489 | $15,598,876,196.17 | 75,160 |
| TX | 92,895,224 | $14,874,325,536.83 | 72,735 |
| PA | 69,163,628 | $10,338,559,012.61 | 50,761 |

### 3. Spend concentration by specialty
Source: `MART_SPEND_BY_SPECIALTY_YEAR`, ordered by total drug cost.

| Specialty | Claims | Gross spend | Prescribers | Cost per claim |
|---|---|---|---|---|
| Internal Medicine | 324,890,230 | $33,988,380,645.79 | 102,764 | $104.61 |
| Nurse Practitioner | 235,237,890 | $32,975,475,449.62 | 211,300 | $140.17 |
| Family Practice | 356,827,924 | $29,496,581,029.42 | 103,916 | $82.66 |
| Hematology-Oncology | 6,469,068 | $13,919,906,045.32 | 8,480 | $2,151.76 |
| Cardiology | 61,345,489 | $11,958,113,730.83 | 18,713 | $194.93 |

Primary-care specialties lead on volume. Hematology-Oncology is the cost-per-claim outlier: 4th by spend from only 6.5M claims, at $2,151.76 per claim against an overall average of $152.62.

### 4. Top drugs by gross spend
Source: `FCT_PRESCRIPTIONS` grouped by brand/generic/flag, ordered by total drug cost. All top 10 are Brand. Top 10 spend is $64,639,460,557.41, which is 30.4% of all 2023 gross spend.

| Brand | Generic | Claims | Gross spend | Cost per claim | Prescribers |
|---|---|---|---|---|---|
| Eliquis | Apixaban | 20,163,420 | $17,392,162,956.07 | $862.56 | 245,552 |
| Ozempic | Semaglutide | 6,416,007 | $8,535,565,766.47 | $1,330.35 | 131,910 |
| Jardiance | Empagliflozin | 7,460,553 | $8,031,744,087.31 | $1,076.56 | 160,206 |
| Trulicity | Dulaglutide | 4,851,616 | $6,666,365,125.90 | $1,374.05 | 109,569 |
| Xarelto | Rivaroxaban | 5,892,811 | $5,511,694,348.01 | $935.33 | 132,410 |
| Trelegy Ellipta | Fluticasone/Umeclidin/Vilanter | 4,532,469 | $4,011,731,369.58 | $885.11 | 80,903 |
| Humira(Cf) Pen | Adalimumab | 426,819 | $3,886,299,635.40 | $9,105.26 | 11,741 |
| Farxiga | Dapagliflozin Propanediol | 3,755,745 | $3,719,615,328.45 | $990.38 | 88,796 |
| Januvia | Sitagliptin Phosphate | 3,498,323 | $3,446,734,330.27 | $985.25 | 98,613 |
| Revlimid | Lenalidomide | 192,504 | $3,437,547,609.95 | $17,857.02 | 5,558 |

Eliquis alone is $17.39B, 8.2% of all gross spend, more than double the second drug. Diabetes drugs fill much of the rest (Ozempic, Jardiance, Trulicity, Farxiga, Januvia). Revlimid and Humira are the cost-per-claim extremes at $17,857.02 and $9,105.26.

## Limitations

- Aggregated public CMS data at provider-and-drug level; no patient-level records.
- Small beneficiary counts are suppressed in the source and loaded as null (see above).
- Drug cost is **gross** cost, not net of manufacturer rebates or discounts, so brand spend share overstates net programme cost.
- One year (2023) loaded so far; year-on-year drivers need a second year.
- Brand/generic flag is derived from brand name vs generic name in the source file.
