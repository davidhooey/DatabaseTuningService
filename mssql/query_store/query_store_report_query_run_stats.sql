use DatabaseName;

select
    q.query_id,
    qp.plan_id,
    qt.query_sql_text,
    cast(query_plan as xml) as 'query_plan',
    rs.*
from
    sys.query_store_plan qp
    inner join
    sys.query_store_query q
        on qp.query_id = q.query_id
    inner join
    sys.query_store_query_text qt
        on q.query_text_id = qt.query_text_id
    inner join
    sys.query_store_runtime_stats rs
        on qp.plan_id = rs.plan_id
where
    qt.query_sql_text like '%query_text_search_string%'
order by
    q.query_id,
    qp.plan_id,
    rs.first_execution_time;
