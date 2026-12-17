{{ config(materialized='table') }}
select distinct brand_name, generic_name, brand_generic_flag
from {{ ref('stg_part_d_prescribers') }}
