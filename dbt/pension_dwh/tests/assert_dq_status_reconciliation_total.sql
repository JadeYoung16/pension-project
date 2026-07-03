select sum(member_count) as total
from {{ ref('dq_status_reconciliation') }}
having sum(member_count) != 11613
