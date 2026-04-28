{{ config(materialized='view') }}

select
    product_id,
    trim(product_name) as product_name,
    category_id,
    trim(brand) as brand,
    price::numeric(10,2) as price,
    is_active::boolean as is_active,
    created_at::timestamp as created_at,
    updated_at::timestamp as updated_at,
    loaded_at::timestamp as loaded_at,
    source_system
from {{ source('bronze', 'products') }}