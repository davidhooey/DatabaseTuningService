select
    getdate() as time_now,
    des.session_id,
    des.status,
    nullif(der.blocking_session_id, 0) as blocking_session_id,
    case
        when der.statement_start_offset is not null
             and der.statement_end_offset is not null then
            substring(
                dest.text,
                (der.statement_start_offset/2)+1,
                ((
                    case der.statement_end_offset
                        when -1 then datalength(dest.text)
                        else der.statement_end_offset
                    end - der.statement_start_offset
                )/2) + 1
            )
        else
            dest.text
    end as query_text,
    dec_dest.text as most_recent_query_text,
    deqp.query_plan,
    dec_deqp.query_plan as most_recent_query_plan,
    der.total_elapsed_time as total_elapsed_time_ms,
    der.total_elapsed_time/1000 as total_elapsed_time_sec,
    der.total_elapsed_time/1000/60 as total_elapsed_time_min,
    der.cpu_time,
    der.reads,
    der.writes,
    der.logical_reads,
    des.host_name,
    des.login_name,
    des.program_name,
    coalesce(db_name(der.database_id), db_name(des.database_id)) as db_name,
    der.request_id,
    der.transaction_id,
    der.wait_type,
    der.wait_time,
    der.last_wait_type,
    der.wait_resource,
    der.open_transaction_count,
    der.open_resultset_count,
    des.transaction_isolation_level,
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
    der.plan_handle,
    dec.most_recent_sql_handle,
    dec_plan.plan_handle as most_recent_plan_handle
from
    sys.dm_exec_sessions as des
    left join
    sys.dm_exec_requests as der
        on der.session_id = des.session_id
    left join
    sys.dm_exec_connections as dec
        on des.session_id = dec.session_id
    outer apply
    sys.dm_exec_sql_text(der.sql_handle) as dest
    outer apply
    sys.dm_exec_sql_text(dec.most_recent_sql_handle) as dec_dest
    outer apply
    sys.dm_exec_query_plan(der.plan_handle) as deqp
    outer apply (
        select top 1 plan_handle
        from sys.dm_exec_query_stats as qs
        where qs.sql_handle = dec.most_recent_sql_handle
        order by qs.last_execution_time desc
    ) as dec_plan
    outer apply
    sys.dm_exec_query_plan(dec_plan.plan_handle) as dec_deqp
where
    des.session_id <> @@spid
    and des.host_name is not null
    and (
        der.session_id is not null
        or exists (
            select 1
            from sys.dm_tran_session_transactions t
            where t.session_id = des.session_id
        )
    )
order by
    coalesce(der.total_elapsed_time, 0) desc;
