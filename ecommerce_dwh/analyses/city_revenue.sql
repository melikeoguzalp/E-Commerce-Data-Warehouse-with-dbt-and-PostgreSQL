select
    c.city,
    count(distinct f.order_id) as total_orders,
    sum(f.net_amount) as net_revenue
from {{ ref('fact_order_items') }} f
join {{ ref('dim_customer') }} c
    on f.customer_key = c.customer_key
where f.payment_status = 'paid'
group by
    c.city
order by
    net_revenue desc;
    