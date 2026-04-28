{{ config(materialized='view') }}

select
    order_item_id,
    order_id,
    product_id,
    quantity::integer as quantity,
    unit_price::numeric(10,2) as unit_price,
    coalesce(discount_amount, 0)::numeric(10,2) as discount_amount,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'order_items') }}