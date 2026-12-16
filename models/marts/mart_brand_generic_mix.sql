{{ config(materialized='table') }}
select
    data_year,
    brand_generic_flag,
    sum(total_claims) as total_claims,
    sum(total_drug_cost) as total_drug_cost,
    sum(total_drug_cost) / nullif(sum(total_claims), 0) as cost_per_claim,
    sum(total_drug_cost) / nullif(sum(sum(total_drug_cost)) over (partition by data_year), 0) as spend_share
from {{ ref('fct_prescriptions') }}
group by 1, 2
