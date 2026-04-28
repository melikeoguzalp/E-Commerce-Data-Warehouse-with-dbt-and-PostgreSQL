{{ config(materialized='view') }}

select
    customer_id,
    trim(first_name) as first_name,
    trim(last_name) as last_name,
    lower(trim(email)) as email,
    initcap(trim(city)) as city,
    initcap(trim(country)) as country,
    created_at::timestamp as created_at,
    updated_at::timestamp as updated_at,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'customers') }}