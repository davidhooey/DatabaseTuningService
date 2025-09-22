/* Replace the value of @sql_handle with the desired SQL handle to retrieve its query plan */
declare @sql_handle varbinary(64) = 0x020000001f099d31fcd13a99fb66e26c16bfb2bb594bda600000000000000000000000000000000000000000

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
    qs.sql_handle = @sql_handle;
