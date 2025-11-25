with historical_sql as
(
    select
        ss.snap_id,
        ss.module,
        ss.sql_id,
        ss.plan_hash_value,
        ss.executions_total,
        ss.elapsed_time_total,
        ss.rows_processed_total,
        ss.px_servers_execs_total,
        ss.sorts_total,
        ss.invalidations_total,
        ss.parse_calls_total,
        ss.buffer_gets_total,
        ss.disk_reads_total,
        ss.optimizer_mode,
        ss.sql_profile,
        st.sql_text
    from
        dba_hist_sqlstat ss
        inner join
        dba_hist_sqltext st
            on ss.sql_id = st.sql_id
    where
        ss.module like 'llserver%'
    and
        (ss.executions_total > 0 or ss.elapsed_time_total > 0)
)
select
    snap_id,
    module,
    sql_id,
    plan_hash_value,
    executions_total,
    round(elapsed_time_total / 1000, 2) as elapsed_time_ms,
    case
    when executions_total > 0 then
        round(elapsed_time_total / executions_total / 1000, 3)
    else
        0
    end as avg_exec_time_ms,
    rows_processed_total,
    px_servers_execs_total,
    sorts_total,
    invalidations_total,
    parse_calls_total,
    buffer_gets_total,
    disk_reads_total,
    optimizer_mode,
    sql_profile,
    sql_text
from
    historical_sql
order by
    avg_exec_time_ms desc
fetch first 50 rows only;
