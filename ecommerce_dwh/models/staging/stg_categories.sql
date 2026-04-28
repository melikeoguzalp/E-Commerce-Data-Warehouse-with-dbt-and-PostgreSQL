{{ config(materialized='view') }}

select
    category_id,
    trim(category_name) as category_name,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'categories') }}