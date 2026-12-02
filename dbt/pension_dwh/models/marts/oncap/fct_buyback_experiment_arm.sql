-- One row per campaign x segment x arm.
-- Population: experiment members, excluding
-- those who applied before the send date.

with members as (

    select *
    from {{ ref('fct_buyback_experiment') }}
    where not applied_before_send

),

agg as (

    select
        campaign_id,
        segment,
        arm,
        count(*) as n_members,
        count(first_app_date) as n_applied,
        -- follow-up of in-window applications,
        -- not cut at the period end
        count(first_app_quote_date) as n_quoted,
        count(first_app_approved_date)
            as n_approved
    from members
    group by 1, 2, 3

)

select
    campaign_id,
    segment,
    arm,
    n_members,
    n_applied,
    n_quoted,
    n_approved,
    n_applied / n_members::float as app_rate,
    n_quoted / n_members::float as quote_rate,
    n_approved / n_members::float
        as approval_rate
from agg