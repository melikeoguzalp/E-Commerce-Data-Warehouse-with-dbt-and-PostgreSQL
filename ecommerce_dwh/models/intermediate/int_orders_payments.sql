{{ config(materialized='view') }}

with orders as (

    select *
    from {{ ref('stg_orders') }}

),

order_items as (

    select *
    from {{ ref('stg_order_items') }}

),

payments as (

    select *
    from {{ ref('stg_payments') }}

),

order_item_aggregates as (

    select
        order_id,

        count(order_item_id) as total_items,
        sum(quantity) as total_quantity,

        sum(quantity * unit_price)::numeric(10,2) as gross_amount,
        sum(discount_amount)::numeric(10,2) as discount_amount,
        sum((quantity * unit_price) - discount_amount)::numeric(10,2) as net_amount

    from order_items
    group by order_id

),

final as (

    select
        o.order_id,
        o.customer_id,
        o.order_date,
        o.order_status,

        p.payment_id,
        p.payment_method,
        p.payment_status,
        p.payment_amount,
        p.payment_date,

        oi.total_items,
        oi.total_quantity,
        oi.gross_amount,
        oi.discount_amount,
        oi.net_amount,

        o.loaded_at

    from orders o

    left join order_item_aggregates oi
        on o.order_id = oi.order_id

    left join payments p
        on o.order_id = p.order_id

)

select *
from final