{{ config(materialized='view') }}

-- Grain: one row per prescriber x drug x year
select
    prescriber_npi,
    prescriber_specialty,
    prescriber_state,
    brand_name,
    generic_name,
    brand_generic_flag,
    data_year,
    sum(total_claims)        as total_claims,
    sum(total_beneficiaries) as total_beneficiaries,
    sum(total_drug_cost)     as total_drug_cost,
    case when sum(total_claims) > 0
         then sum(total_drug_cost) / sum(total_claims) end as cost_per_claim
from {{ ref('stg_part_d_prescribers') }}
group by 1,2,3,4,5,6,7
