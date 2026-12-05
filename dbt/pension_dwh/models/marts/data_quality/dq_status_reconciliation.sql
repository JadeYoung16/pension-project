{{ 
    config( materialized = 'view')
}}

with 

current_member as ( 
    select
        member_id, 
        status 
    from {{ ref('dim_member') }}
    where valid_to is null
),

contributed as (
    select distinct dm.member_id
    from {{ ref('fct_transaction') }} as ft 
    inner join {{ ref('dim_member') }} as dm
        on ft.member_sk = dm.member_sk
    where transaction_status = 'ok'
),
    
final as (
    select
        cm.status,
        count(distinct cm.member_id) as member_count
    from current_member as cm
    inner join contributed as c
        on cm.member_id = c.member_id
    where cm.status != 'Active'
    group by cm.status
)

select * from final
