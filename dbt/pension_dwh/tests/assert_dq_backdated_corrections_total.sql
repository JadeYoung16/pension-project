select
    count(*) as total_rows,
    count(case when is_missing then 1 end) as missing_rows
from {{ ref('dq_backdated_salary_corrections') }}
having
    count(*) != 346
    or count(case when is_missing then 1 end) != 7
    