select
    qt.text AS query_text,
    qs.sql_handle,
    qs.plan_handle,
    qp.query_plan
from
    sys.dm_exec_query_stats as qs
    cross apply
    sys.dm_exec_sql_text(qs.sql_handle) as qt
    cross apply
    sys.dm_exec_query_plan(qs.plan_handle) as qp
where
    qt.text like '%query_search_string%';
