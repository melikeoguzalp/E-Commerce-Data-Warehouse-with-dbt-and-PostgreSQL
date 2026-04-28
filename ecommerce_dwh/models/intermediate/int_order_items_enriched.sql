{{ config(materialized='view') }}

with order_items as (

    select *
    from {{ ref('stg_order_items') }}

),

orders as (

    select *
    from {{ ref('stg_orders') }}

),

products as (

    select *
    from {{ ref('stg_products') }}

),

categories as (

    select *
    from {{ ref('stg_categories') }}

),

payments as (

    select *
    from {{ ref('stg_payments') }}

),

enriched as (

    select
        oi.order_item_id,
        oi.order_id,
        o.customer_id,
        oi.product_id,
        p.product_name,
        p.category_id,
        c.category_name,
        p.brand,

        o.order_date,
        o.order_status,

        pay.payment_id,
        pay.payment_method,
        pay.payment_status,

        oi.quantity,
        oi.unit_price,
        oi.discount_amount,

        (oi.quantity * oi.unit_price)::numeric(10,2) as gross_amount,

        ((oi.quantity * oi.unit_price) - oi.discount_amount)::numeric(10,2) as net_amount,

        oi.loaded_at

    from order_items oi

    left join orders o
        on oi.order_id = o.order_id

    left join products p
        on oi.product_id = p.product_id

    left join categories c
        on p.category_id = c.category_id

    left join payments pay
        on oi.order_id = pay.order_id

)

select *
from enriched