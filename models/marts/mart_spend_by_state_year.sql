{{ config(materialized='table') }}

select
    prescriber_state,
    data_year,
    count(distinct prescriber_npi) as prescribers,
    sum(total_claims)              as total_claims,
    sum(total_drug_cost)           as total_drug_cost,
    sum(total_drug_cost) / nullif(sum(total_claims), 0) as cost_per_claim,
    sum(case when brand_generic_flag = 'Brand' then total_drug_cost else 0 end)
        / nullif(sum(total_drug_cost), 0) as brand_spend_share
from {{ ref('fct_prescriptions') }}
group by 1, 2
