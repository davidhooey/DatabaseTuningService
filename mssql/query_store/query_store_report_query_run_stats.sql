use DatabaseName;

select
    q.query_id,
    qp.plan_id,
    qt.query_sql_text,
    cast(query_plan as xml) as 'query_plan',
    rsi.start_time,
    rsi.end_time,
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
    inner join
    sys.query_store_runtime_stats_interval rsi
        on rs.runtime_stats_interval_id = rsi.runtime_stats_interval_id
where
    qt.query_sql_text like '%query_text_search_string%'
and
    rsi.start_time >= '2022-11-29 08:00:00'
and
    rsi.end_time <= '2022-11-30 17:00:00'
order by
    /* By Start Time */
    /* rsi.start_time; */
    /* By Average Duration */
    rs.avg_duration desc;
    /* By Max Duration */
    /* rs.max_duration desc; */
    /* By Average CPU Time */
    /* rs.avg_cpu_time desc; */
    /* By Logical Reads */
    /* rs.avg_logical_io_reads desc; */
    /* By Physical Reads */
    /* rs.avg_physical_io_reads desc; */
