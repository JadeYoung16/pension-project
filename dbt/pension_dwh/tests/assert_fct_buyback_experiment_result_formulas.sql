-- Recompute se, CI bounds and the SRM flag
-- from the vars. Catches a hard-coded z or
-- threshold drifting from dbt_project.yml.

{% set metrics = ['app', 'quote', 'approval'] %}
{% set z = var('experiment_ci_z') %}
{% set tol = 1e-12 %}

select campaign_id, segment
from {{ ref('fct_buyback_experiment_result') }}
where false
{% for m in metrics %}
   or abs({{ m }}_rate_se - sqrt(
          {{ m }}_rate_t * (1 - {{ m }}_rate_t)
              / n_members_t
        + {{ m }}_rate_c * (1 - {{ m }}_rate_c)
              / n_members_c)) > {{ tol }}
   or abs({{ m }}_rate_ci_low
        - ({{ m }}_rate_diff
           - {{ z }} * {{ m }}_rate_se))
        > {{ tol }}
   or abs({{ m }}_rate_ci_high
        - ({{ m }}_rate_diff
           + {{ z }} * {{ m }}_rate_se))
        > {{ tol }}
{% endfor %}
   or is_srm_flagged
      <> (srm_chi2
          > {{ var('srm_chi2_threshold') }})