select
    count(*) as total_orders,
    sum(net_amount) as total_revenue,
    avg(net_amount) as average_order_value
from {{ ref('fact_orders') }}
where payment_status = 'paid';