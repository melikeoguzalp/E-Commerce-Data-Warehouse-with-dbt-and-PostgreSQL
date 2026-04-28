select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.city,
    count(distinct f.order_id) as total_orders,
    sum(f.net_amount) as total_spent
from {{ ref('fact_order_items') }} f
join {{ ref('dim_customer') }} c
    on f.customer_key = c.customer_key
where f.payment_status = 'paid'
group by
    c.customer_id,
    c.first_name,
    c.last_name,
    c.city
order by
    total_spent desc
limit 20;
