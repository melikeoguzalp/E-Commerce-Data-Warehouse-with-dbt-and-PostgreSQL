{{ config(materialized='view') }}

select
    order_id,
    customer_id,
    order_date::timestamp as order_date,
    lower(trim(order_status)) as order_status,
    updated_at::timestamp as updated_at,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'orders') }}