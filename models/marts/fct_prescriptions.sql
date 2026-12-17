{{ config(materialized='table') }}

select
md5(concat_ws('|', coalesce(prescriber_npi, ''), coalesce(prescriber_specialty, ''), coalesce(prescriber_state, ''), coalesce(brand_name, ''), coalesce(generic_name, ''), coalesce(data_year::varchar, ''))) as prescription_key,
   prescriber_npi,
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
