select
    p.category_name,
    count(distinct f.order_id) as total_orders,
    sum(f.quantity) as total_quantity_sold,
    sum(f.net_amount) as net_revenue
from {{ ref('fact_order_items') }} f
join {{ ref('dim_product') }} p
    on f.product_key = p.product_key
where f.payment_status = 'paid'
group by
    p.category_name
order by
    net_revenue desc;