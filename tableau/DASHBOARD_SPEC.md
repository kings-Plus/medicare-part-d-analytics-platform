# Tableau Public dashboard spec

Style: navy #0F2A44, accent gold #C9A227, clean sans-serif. Every KPI shows its definition in a tooltip/footnote.

## 1. Executive KPI overview
- KPI tiles: Total drug cost, Total claims, Cost per claim, Prescribers, Brand spend share
- Trend: spend and cost per claim by year (add second year for YoY)
- Top 10 drugs by spend (bar), Top 10 specialties by spend (bar)
- Filters: year, state, specialty, brand/generic

## 2. Geographic spend
- State choropleth: total spend and cost per claim (toggle via parameter)
- Ranked state table with brand spend share
- Scatter: cost per claim vs brand share by state (outlier story)

## 3. Provider & specialty drill-down
- Specialty table: prescribers, claims, spend, cost per claim
- Distribution: cost-per-claim histogram by specialty
- Outlier view: top prescribers by cost per claim with minimum-claims filter (avoid small-n noise)
