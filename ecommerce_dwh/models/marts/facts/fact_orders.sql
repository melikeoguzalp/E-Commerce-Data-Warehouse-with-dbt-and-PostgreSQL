{{ config(
    materialized='table',
    schema='gold'
) }}

with orders as (

    select *
    from {{ ref('int_orders_payments') }}

),

dim_customer as (

    select *
    from {{ ref('dim_customer') }}

),

dim_date as (

    select *
    from {{ ref('dim_date') }}

),

final as (

    select
        o.order_id as order_key,
        o.order_id,

        dc.customer_key,
        dd.date_key,

        o.order_status,
        o.payment_status,
        o.payment_method,

        o.total_items,
        o.total_quantity,
        o.gross_amount,
        o.discount_amount,
        o.net_amount,
        o.payment_amount,

        o.order_date,
        o.payment_date,
        o.loaded_at

    from orders o

    left join dim_customer dc
        on o.customer_id = dc.customer_id

    left join dim_date dd
        on o.order_date::date = dd.date_day

)

select *
from final