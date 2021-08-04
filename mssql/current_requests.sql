select
    getdate() time_now,
    der.session_id,
    der.status,
    der.blocking_session_id,
    case
    when deqs.statement_start_offset is not null and deqs.statement_end_offset is not null then
        substring(
            dest.text,
            (deqs.statement_start_offset/2)+1,
            ((
                case deqs.statement_end_offset
                when -1 then
                    datalength(dest.text)
                else
                    deqs.statement_end_offset
                end - deqs.statement_start_offset
            )/2) + 1
        )
    else
        dest.text
    end as query_text,
    deqp.query_plan,
    der.total_elapsed_time total_elapsed_time_ms,
    der.total_elapsed_time/1000 total_elapsed_time_sec,
    der.total_elapsed_time/1000/60 total_elapsed_time_min,
    der.cpu_time,
    der.reads,
    der.writes,
    der.logical_reads,
    des.host_name,
    dec.client_net_address,
    des.login_name,
    des.program_name,
    db_name(der.database_id) db_name,
    der.request_id,
    der.transaction_id,
    der.wait_type,
    der.wait_time,
    der.last_wait_type,
    der.wait_resource,
    der.open_transaction_count,
    der.open_resultset_count,
    der.transaction_isolation_level,
    case des.transaction_isolation_level
        when 0 then 'Unspecified'
        when 1 then 'ReadUncommitted'
        when 2 then 'ReadCommitted'
        when 3 then 'Repeatable'
        when 4 then 'Serializable'
        when 5 then 'Snapshot'
    end as transaction_isolation_level_text,
    der.row_count,
    dest.objectid,
    der.sql_handle,
    der.plan_handle
from
    sys.dm_exec_connections dec
    inner join
    sys.dm_exec_sessions as des
        on des.session_id = dec.session_id
    inner join
    sys.dm_exec_requests as der
        on der.session_id = des.session_id
    cross apply
    sys.dm_exec_sql_text(der.sql_handle) as dest
    cross apply
    sys.dm_exec_query_plan(der.plan_handle) as deqp
    left outer join
    sys.dm_exec_query_stats deqs
        on deqs.sql_handle = der.sql_handle
order by
    der.total_elapsed_time desc;
