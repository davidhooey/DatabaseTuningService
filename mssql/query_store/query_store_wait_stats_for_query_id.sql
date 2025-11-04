select
    qsq.query_id as query_id,
    qsp.plan_id as plan_id,
    qsws.wait_category_desc as wait_category,
    sum(qsws.total_query_wait_time_ms) as total_wait_ms,
    avg(qsws.avg_query_wait_time_ms) as avg_wait_ms,
    avg(qsws.stdev_query_wait_time_ms) as stdev_avg_wait_ms,
    min(qsws.avg_query_wait_time_ms) as min_avg_wait_ms,
    max(qsws.avg_query_wait_time_ms) as max_avg_wait_ms,
    count(distinct qsws.runtime_stats_interval_id) as num_intervals,
    qsq.query_hash as query_hash,
    qsp.query_plan_hash as query_plan_hash,
    qsp.is_forced_plan as is_forced_plan,
    qst.query_sql_text as sql_text,
    qsp.query_plan as query_plan
from
    sys.query_store_query as qsq
    inner join
    sys.query_store_plan as qsp
        on qsq.query_id = qsp.query_id
    inner join
    sys.query_store_wait_stats as qsws
        on qsp.plan_id = qsws.plan_id
    inner join
    sys.query_store_query_text as qst
        on qsq.query_text_id = qst.query_text_id
where
    qsq.query_id = 26
group by
    qsq.query_id,
    qsp.plan_id,
    qsws.wait_category_desc,
    qsq.query_hash,
    qsp.query_plan_hash,
    qsp.is_forced_plan,
    qst.query_sql_text,
    qsp.query_plan
order by
    total_wait_ms desc;
