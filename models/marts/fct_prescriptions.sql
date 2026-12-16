{{ config(materialized='table') }}

select
md5(concat_ws('|', prescriber_npi, prescriber_specialty, prescriber_state, brand_name, generic_name, data_year::varchar)) as prescription_key,
    prescriber_specialty,
    prescriber_state,
    brand_name,
    generic_name,
    brand_generic_flag,
    data_year,
    total_claims,
    total_beneficiaries,
    total_drug_cost,
    cost_per_claim
from {{ ref('int_provider_drug_year') }}
