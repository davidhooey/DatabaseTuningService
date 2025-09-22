/* Replace the value of @plan_handle with the desired plan handle to retrieve its query plan */
declare @plan_handle varbinary(64) = 0x0600050096BA5B1DF03C8993A902000001000000000000000000000000000000000000000000000000000000

select
    qs.sql_handle,
    qs.plan_handle,
    qt.text AS query_text,
    qp.query_plan
from
    sys.dm_exec_query_stats as qs
    cross apply
    sys.dm_exec_sql_text(qs.sql_handle) as qt
    cross apply
    sys.dm_exec_query_plan(qs.plan_handle) as qp
where
    qs.plan_handle = @plan_handle;
