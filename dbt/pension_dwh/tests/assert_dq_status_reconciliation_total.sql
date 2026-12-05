{{ config(severity = 'warn') }}

-- Warn if any member with ok
-- contributions is not Active.
-- coalesce: sum() over an empty
-- table is NULL, and NULL != 0
-- would silently pass.
select
    coalesce(sum(member_count), 0)
        as total
from {{ ref('dq_status_reconciliation') }}
having coalesce(sum(member_count), 0)
    != 0