{{ config(
    materialized='table',
    schema='gold'
) }}

with source as (

    select *
    from {{ ref('customers_snapshot') }}

),

final as (

    select
        row_number() over (
            order by customer_id, dbt_valid_from
        ) as customer_key,

        customer_id,
        first_name,
        last_name,
        email,
        city,
        country,
        created_at,
        updated_at,

        dbt_valid_from as valid_from,
        dbt_valid_to as valid_to,

        case
            when dbt_valid_to is null then true
            else false
        end as is_current

    from source

)

select *
from final