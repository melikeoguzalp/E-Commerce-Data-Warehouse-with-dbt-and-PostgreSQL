{{ config(
    materialized='table',
    schema='gold'
) }}

with order_items as (

    select *
    from {{ ref('int_order_items_enriched') }}

),

dim_customer as (

    select *
    from {{ ref('dim_customer') }}

),

dim_product as (

    select *
    from {{ ref('dim_product') }}

),

dim_date as (

    select *
    from {{ ref('dim_date') }}

),

final as (

    select
        oi.order_item_id as order_item_key,
        oi.order_item_id,
        oi.order_id,

        dc.customer_key,
        dp.product_key,
        dd.date_key,

        oi.quantity,
        oi.unit_price,
        oi.discount_amount,
        oi.gross_amount,
        oi.net_amount,

        oi.order_status,
        oi.payment_status,
        oi.payment_method,

        oi.loaded_at

    from order_items oi

    left join dim_customer dc
        on oi.customer_id = dc.customer_id

    left join dim_product dp
        on oi.product_id = dp.product_id

    left join dim_date dd
        on oi.order_date::date = dd.date_day

)

select *
from final