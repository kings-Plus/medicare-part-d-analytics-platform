{{ config(materialized='table') }}
select distinct prescriber_state as state_code
from {{ ref('stg_part_d_prescribers') }}
