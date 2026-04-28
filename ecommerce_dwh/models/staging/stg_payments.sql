{{ config(materialized='view') }}

select
    payment_id,
    order_id,
    lower(trim(payment_method)) as payment_method,
    lower(trim(payment_status)) as payment_status,
    payment_amount::numeric(10,2) as payment_amount,
    payment_date::timestamp as payment_date,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'payments') }}
