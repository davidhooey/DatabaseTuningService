with sql_stats as
(
    select
        module,
        sql_id,
        child_number,
        plan_hash_value,
        executions,
        elapsed_time,
        rows_processed,
        px_servers_executions,
        sorts,
        invalidations,
        parse_calls,
        buffer_gets,
        disk_reads,
        optimizer_mode,
        is_bind_sensitive,
        is_bind_aware,
        is_shareable,
        sql_profile,
        sql_plan_baseline,
        sql_text
    from
        v$sql
    where
        module like 'llserver%'
    and
        (executions > 0 or elapsed_time > 0)
)
select
    module,
    sql_id,
    child_number,
    plan_hash_value,
    executions,
    round(elapsed_time / 1000, 2) as elapsed_time_ms,
    case
    when executions > 0 then
        round(elapsed_time / executions / 1000, 3)
    else
        0
    end as avg_exec_time_ms,
    rows_processed,
    px_servers_executions,
    sorts,
    invalidations,
    parse_calls,
    buffer_gets,
    disk_reads,
    optimizer_mode,
    is_bind_sensitive,
    is_bind_aware,
    is_shareable,
    sql_profile,
    sql_plan_baseline,
    sql_text
from
    sql_stats
order by
    avg_exec_time_ms desc
fetch first 100 rows only;
