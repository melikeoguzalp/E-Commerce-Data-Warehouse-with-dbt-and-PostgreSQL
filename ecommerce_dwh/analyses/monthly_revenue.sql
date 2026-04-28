select
    d.year,
    d.month,
    trim(d.month_name) as month_name,
    count(distinct f.order_id) as total_orders,
    sum(f.net_amount) as net_revenue,
    sum(f.gross_amount) as gross_revenue
from {{ ref('fact_order_items') }} f
join {{ ref('dim_date') }} d
    on f.date_key = d.date_key
where f.payment_status = 'paid'
group by
    d.year,
    d.month,
    trim(d.month_name)
order by
    d.year,
    d.month;