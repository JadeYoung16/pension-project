-- Every campaign x segment in the arm model
-- has exactly one result row, and each _t / _c
-- column equals the matching arm row.

{% set cols = [
    'n_members', 'n_applied', 'n_quoted',
    'n_approved', 'app_rate', 'quote_rate',
    'approval_rate'
] %}

with arm as (

    select *
    from {{ ref('fct_buyback_experiment_arm') }}

),

expected as (

    select distinct campaign_id, segment
    from arm

)

select
    e.campaign_id as e_campaign_id,
    r.campaign_id as r_campaign_id,
    coalesce(e.segment, r.segment) as segment
from expected as e
full outer join
    {{ ref('fct_buyback_experiment_result') }}
        as r
    on  r.campaign_id = e.campaign_id
    and r.segment = e.segment
left join arm as t
    on  t.campaign_id = e.campaign_id
    and t.segment = e.segment
    and t.arm = 'treatment'
left join arm as c
    on  c.campaign_id = e.campaign_id
    and c.segment = e.segment
    and c.arm = 'control'
where e.campaign_id is null
   or r.campaign_id is null
   {% for col in cols %}
   or r.{{ col }}_t is distinct from t.{{ col }}
   or r.{{ col }}_c is distinct from c.{{ col }}
   {% endfor %}