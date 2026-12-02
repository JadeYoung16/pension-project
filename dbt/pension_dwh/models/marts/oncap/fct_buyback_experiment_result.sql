-- One row per campaign x segment: treatment
-- vs control, read from
-- fct_buyback_experiment_arm.
-- CI: normal approximation, two-sided.
-- SRM: chi-square against a 50/50 design.

{% set cols = [
    'n_members', 'n_applied', 'n_quoted',
    'n_approved', 'app_rate', 'quote_rate',
    'approval_rate'
] %}
{% set metrics = ['app', 'quote', 'approval'] %}
{% set z = var('experiment_ci_z') %}

with arms as (

    select *
    from {{ ref('fct_buyback_experiment_arm') }}

),

-- arm moves from rows to columns (_t / _c)
paired as (

    select
        campaign_id,
        segment,
        {% for c in cols %}
        max(iff(arm = 'treatment', {{ c }}, null))
            as {{ c }}_t,
        max(iff(arm = 'control', {{ c }}, null))
            as {{ c }}_c
        {{- ',' if not loop.last }}
        {% endfor %}
    from arms
    group by 1, 2

),

diffs as (

    select
        *,
        {% for m in metrics %}
        {{ m }}_rate_t - {{ m }}_rate_c
            as {{ m }}_rate_diff,
        sqrt(
            {{ m }}_rate_t * (1 - {{ m }}_rate_t)
                / n_members_t
          + {{ m }}_rate_c * (1 - {{ m }}_rate_c)
                / n_members_c
        ) as {{ m }}_rate_se
        {{- ',' if not loop.last }}
        {% endfor %}
    from paired

),

intervals as (

    select
        *,
        {% for m in metrics %}
        {{ m }}_rate_diff - {{ z }} * {{ m }}_rate_se
            as {{ m }}_rate_ci_low,
        {{ m }}_rate_diff + {{ z }} * {{ m }}_rate_se
            as {{ m }}_rate_ci_high
        {{- ',' if not loop.last }}
        {% endfor %}
    from diffs

),

final as (

    select
        *,
        -- primary metric only
        app_rate_ci_low > 0
            or app_rate_ci_high < 0
            as is_app_rate_significant,
        -- with expected = (t + c) / 2, the
        -- chi-square sum simplifies to
        -- (t - c)^2 / (t + c)
        power(n_members_t - n_members_c, 2)
            / (n_members_t + n_members_c)
            as srm_chi2,
        srm_chi2
            > {{ var('srm_chi2_threshold') }}
            as is_srm_flagged
    from intervals

)

select * from final