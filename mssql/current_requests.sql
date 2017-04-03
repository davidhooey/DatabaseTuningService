select
    des.program_name,
    des.login_name,
    des.host_name,
    dec.client_net_address,
    der.session_id,
    der.database_id,
    der.request_id,
    der.transaction_id,
    der.status,
    der.sql_handle,
    der.plan_handle,
    der.blocking_session_id,
    der.wait_type,
    der.wait_time,
    der.last_wait_type,
    der.wait_resource,
    der.open_transaction_count,
    der.open_resultset_count,
    der.cpu_time,
    der.total_elapsed_time,
    der.reads,
    der.writes,
    der.logical_reads,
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
    dest.text,
    deqp.query_plan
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
where
    -- Activity by application
    des.program_name = 'Content Server Core C++ Components'
    -- Query
    --lower(dest.text) like '%search string%'
go
