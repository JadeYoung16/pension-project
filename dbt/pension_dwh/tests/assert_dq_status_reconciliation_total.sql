-- 断言 dq_status_reconciliation 的 member_count 总和 = 11613
-- 若总和漂移，说明底层数据变了或逻辑被意外改动，需要复核

select sum(member_count) as total
from {{ ref('dq_status_reconciliation') }}
having sum(member_count) != 11613
