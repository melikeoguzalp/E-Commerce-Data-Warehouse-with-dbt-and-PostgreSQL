{{ config(
    materialized='table',
    schema='gold'
) }}

select
    p.product_id as product_key,
    p.product_id,
    p.product_name,
    p.category_id,
    c.category_name,
    p.brand,
    p.price,
    p.is_active,
    p.created_at,
    p.updated_at
from {{ ref('stg_products') }} p
left join {{ ref('stg_categories') }} c
    on p.category_id = c.category_id