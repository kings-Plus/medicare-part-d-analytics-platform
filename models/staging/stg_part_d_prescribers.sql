{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'part_d_prescribers') }}
),

cleaned as (
    select
        cast(prescriber_npi as varchar)                as prescriber_npi,
        initcap(trim(prescriber_last_name))            as prescriber_last_name,
        initcap(trim(prescriber_first_name))           as prescriber_first_name,
        trim(prescriber_specialty)                     as prescriber_specialty,
        upper(trim(prescriber_state))                  as prescriber_state,
        trim(brand_name)                               as brand_name,
        trim(generic_name)                             as generic_name,
        case when upper(trim(brand_name)) = upper(trim(generic_name))
             then 'Generic' else 'Brand' end           as brand_generic_flag,
        total_claims,
        total_beneficiaries,
        total_drug_cost,
        data_year
    from source
    where prescriber_npi is not null
)

select * from cleaned
