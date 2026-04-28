{{ config(
    materialized='table',
    schema='gold'
) }}

select
    customer_id as customer_key,
    customer_id,
    first_name,
    last_name,
    email,
    city,
    country,
    created_at,
    updated_at
from {{ ref('stg_customers') }}