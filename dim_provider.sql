{{ config(materialized='table') }}
select distinct prescriber_npi, prescriber_specialty, prescriber_state
from {{ ref('stg_part_d_prescribers') }}
