use DatabaseName;

select top 10
    q.query_id,
    qp.plan_id,
    qt.query_sql_text,
    cast(query_plan as xml) as 'query_plan',
    rs.avg_duration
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
order by
    rs.avg_duration desc;
