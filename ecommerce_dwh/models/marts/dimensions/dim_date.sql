{{ config(
    materialized='table',
    schema='gold'
) }}

with dates as (

    select distinct
        order_date::date as date_day
    from {{ ref('stg_orders') }}

),

final as (

    select
        to_char(date_day, 'YYYYMMDD')::integer as date_key,
        date_day,

        extract(day from date_day)::integer as day,
        extract(month from date_day)::integer as month,
        to_char(date_day, 'Month') as month_name,
        extract(quarter from date_day)::integer as quarter,
        extract(year from date_day)::integer as year,

        extract(isodow from date_day)::integer as day_of_week,
        to_char(date_day, 'Day') as day_name,

        case
            when extract(isodow from date_day) in (6, 7) then true
            else false
        end as is_weekend

    from dates

)

select *
from final