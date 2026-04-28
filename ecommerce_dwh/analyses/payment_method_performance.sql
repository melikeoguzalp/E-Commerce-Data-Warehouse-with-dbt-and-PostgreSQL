select
    payment_method,
    payment_status,
    count(*) as total_orders,
    sum(net_amount) as net_revenue
from {{ ref('fact_orders') }}
group by
    payment_method,
    payment_status
order by
    net_revenue desc;
    