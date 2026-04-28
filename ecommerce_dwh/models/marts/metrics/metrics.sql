{{ config(
    materialized='table',
    schema='gold'
) }}

with orders as (

    select *
    from {{ ref('fact_orders') }}

),

order_items as (

    select *
    from {{ ref('fact_order_items') }}

),

daily_order_metrics as (

    select
        date_key,

        count(order_id) as total_orders,

        sum(case when payment_status = 'paid' then 1 else 0 end) as paid_orders,
        sum(case when order_status = 'cancelled' then 1 else 0 end) as cancelled_orders,
        sum(case when order_status = 'refunded' then 1 else 0 end) as refunded_orders,

        sum(case when payment_status = 'paid' then gross_amount else 0 end)::numeric(12,2) as gross_revenue,
        sum(case when payment_status = 'paid' then net_amount else 0 end)::numeric(12,2) as net_revenue,
        sum(case when payment_status = 'paid' then discount_amount else 0 end)::numeric(12,2) as discount_amount,

        case
            when sum(case when payment_status = 'paid' then 1 else 0 end) = 0 then 0
            else
                (
                    sum(case when payment_status = 'paid' then net_amount else 0 end)
                    /
                    sum(case when payment_status = 'paid' then 1 else 0 end)
                )::numeric(12,2)
        end as average_order_value,

        case
            when count(order_id) = 0 then 0
            else
                (
                    sum(case when payment_status = 'paid' then 1 else 0 end)::numeric
                    / count(order_id)::numeric
                    * 100
                )::numeric(5,2)
        end as payment_success_rate

    from orders
    group by date_key

),

daily_item_metrics as (

    select
        date_key,

        sum(case when payment_status = 'paid' then quantity else 0 end) as total_quantity_sold

    from order_items
    group by date_key

),

final as (

    select
        d.date_key,
        d.date_day,
        d.year,
        d.month,
        trim(d.month_name) as month_name,
        d.day,

        coalesce(o.total_orders, 0) as total_orders,
        coalesce(o.paid_orders, 0) as paid_orders,
        coalesce(o.cancelled_orders, 0) as cancelled_orders,
        coalesce(o.refunded_orders, 0) as refunded_orders,

        coalesce(o.gross_revenue, 0) as gross_revenue,
        coalesce(o.net_revenue, 0) as net_revenue,
        coalesce(o.discount_amount, 0) as discount_amount,

        coalesce(o.average_order_value, 0) as average_order_value,
        coalesce(o.payment_success_rate, 0) as payment_success_rate,

        coalesce(i.total_quantity_sold, 0) as total_quantity_sold

    from {{ ref('dim_date') }} d

    left join daily_order_metrics o
        on d.date_key = o.date_key

    left join daily_item_metrics i
        on d.date_key = i.date_key

)

select *
from final