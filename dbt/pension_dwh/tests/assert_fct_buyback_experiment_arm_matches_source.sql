-- Re-aggregate fct_buyback_experiment and
-- compare with fct_buyback_experiment_arm.
-- Catches missing / extra groups (row count)
-- and count mismatches.

with expected as (

    select
        campaign_id,
        segment,
        arm,
        count(*) as n_members,
        count(first_app_date) as n_applied,
        count(first_app_quote_date) as n_quoted,
        count(first_app_approved_date)
            as n_approved
    from {{ ref('fct_buyback_experiment') }}
    where not applied_before_send
    group by 1, 2, 3

)

select
    e.campaign_id as e_campaign_id,
    a.campaign_id as a_campaign_id,
    e.segment,
    e.arm
from expected as e
full outer join
    {{ ref('fct_buyback_experiment_arm') }} as a
    on  a.campaign_id = e.campaign_id
    and a.segment = e.segment
    and a.arm = e.arm
where e.campaign_id is null
   or a.campaign_id is null
   or a.n_members <> e.n_members
   or a.n_applied <> e.n_applied
   or a.n_quoted <> e.n_quoted
   or a.n_approved <> e.n_approved