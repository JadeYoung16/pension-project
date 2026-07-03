{{
    config (materialized= 'view')
}}

select
    member_id,
    employer_id,
    annual_salary,
    annual_salary is null as is_missing,
    change_reason,
    effective_date,
    reported_at,
    datediff('day',effective_date,reported_at::date) as lag_days
from {{ ref('dim_salary_history') }}
where
    change_reason = 'correction'
    and reported_at::date > effective_date
order by lag_days desc
