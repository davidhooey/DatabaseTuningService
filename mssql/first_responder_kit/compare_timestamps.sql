declare @SlowTime datetimeoffset = '2025-02-19 03:30:03.2056990 -06:00';
declare @FastTime datetimeoffset = '2025-02-19 14:40:04.2079642 -06:00';

print '==== Blitz (Slow) ====';
select 'Blitz_Slow' as Report, *
from BlitzFirst
where CheckDate = @SlowTime
order by id;

print '==== Blitz (Fast) ====';
select 'Blitz_Fast' as Report, *
from BlitzFirst
where CheckDate = @FastTime
order by id;

print '==== FileStats Comparison ====';
with
slow as
(
    select
        'BlitzFirst_FileStats' as Report,
        ServerName,
        DatabaseName,
        FileLogicalName,
        PhysicalName,
        TypeDesc,
        SizeOnDiskMB,
        io_stall_read_ms,
        num_of_reads,
        io_stall_read_ms/num_of_reads as avg_read_ms,
        bytes_read,
        io_stall_write_ms,
        num_of_writes,
        io_stall_write_ms/num_of_writes as avg_write_ms,
        bytes_written
    from
        BlitzFirst_FileStats
    where
        CheckDate = @SlowTime
),
fast as
(
    select
        'BlitzFirst_FileStats' as Report,
        ServerName,
        DatabaseName,
        FileLogicalName,
        PhysicalName,
        TypeDesc,
        SizeOnDiskMB,
        io_stall_read_ms,
        num_of_reads,
        io_stall_read_ms/num_of_reads as avg_read_ms,
        bytes_read,
        io_stall_write_ms,
        num_of_writes,
        io_stall_write_ms/num_of_writes as avg_write_ms,
        bytes_written
    from
        BlitzFirst_FileStats
    where
        CheckDate = @FastTime
)
select
    s.Report as Report,
    s.ServerName as ServerName,
    s.DatabaseName as DatabaseName,
    s.FileLogicalName as FileLogicalName,
    s.PhysicalName as PhysicalName,
    s.TypeDesc as TypeDesc,
    s.SizeOnDiskMB as slow_SizeOnDiskMB,
    f.SizeOnDiskMB as fast_SizeOnDiskMB,
    s.io_stall_read_ms as slow_io_read_ms,
    f.io_stall_read_ms as fast_io_read_ms,
    s.num_of_reads as slow_num_reads,
    f.num_of_reads as fast_num_reads,
    s.avg_read_ms as slow_avg_read_ms,
    f.avg_read_ms as fast_avg_read_ms,
    s.bytes_read as slow_bytes_read,
    f.bytes_read as fast_bytes_read,
    s.io_stall_write_ms as slow_io_write_ms,
    f.io_stall_write_ms as fast_io_write_ms,
    s.num_of_writes as slow_num_writes,
    f.num_of_writes as fast_num_writes,
    s.avg_write_ms as slow_avg_write_ms,
    f.avg_write_ms as fast_avg_write_ms,
    s.bytes_written as slow_bytes_written,
    f.bytes_written as fast_bytes_written
from
    slow s
    inner join
    fast f
        on s.ServerName = f.ServerName
        and s.DatabaseName = f.DatabaseName
        and s.FileLogicalName = f.FileLogicalName
        and s.PhysicalName = f.PhysicalName
        and s.TypeDesc = f.TypeDesc
order by
    ServerName,
    DatabaseName,
    FileLogicalName,
    PhysicalName,
    TypeDesc;

print '==== PerfmonStats Comparison ====';
with
slow as
(
    select
        'BlitzFirst_PerfmonStats' as Report,
        object_name,
        counter_name,
        instance_name,
        value_delta,
        value_per_second
    from
        BlitzFirst_PerfmonStats
    where
        CheckDate = @SlowTime
),
fast as
(
    select
        'BlitzFirst_PerfmonStats' as Report,
        object_name,
        counter_name,
        instance_name,
        value_delta,
        value_per_second
    from
        BlitzFirst_PerfmonStats
    where
        CheckDate = @FastTime
)
select
    s.Report as Report,
    s.object_name as object_name,
    s.counter_name as counter_name,
    s.instance_name as instance_name,
    s.value_delta as slow_value_delta,
    f.value_delta as fast_value_delta,
    s.value_per_second as slow_value_per_second,
    f.value_per_second as fast_value_per_second,
    s.value_per_second - f.value_per_second as value_per_second_diff
from
    slow s
    inner join
    fast f
        on s.object_name = f.object_name
        and s.counter_name = f.counter_name
        and s.instance_name = f.instance_name
order by
    object_name,
    counter_name,
    instance_name;

print '==== WaitStats Comparison ====';
with
slow as
(
    select
        'BlitzFirst_WaitStats' as Report,
        ServerName,
        wait_type,
        wait_time_ms,
        signal_wait_time_ms,
        waiting_tasks_count
    from
        BlitzFirst_WaitStats
    where
        CheckDate = @SlowTime
),
fast as
(
    select
        'BlitzFirst_WaitStats' as Report,
        ServerName,
        wait_type,
        wait_time_ms,
        signal_wait_time_ms,
        waiting_tasks_count
    from
        BlitzFirst_WaitStats
    where
        CheckDate = @FastTime
)
select
    s.Report as Report,
    s.ServerName as ServerName,
    s.wait_type as wait_type,
    s.wait_time_ms as slow_wait_time_ms,
    f.wait_time_ms as fast_wait_time_ms,
    s.wait_time_ms - f.wait_time_ms as wait_time_ms_diff,
    s.signal_wait_time_ms as slow_signal_wait_time_ms,
    f.signal_wait_time_ms as fast_signal_wait_time_ms,
    s.signal_wait_time_ms - f.signal_wait_time_ms as signal_wait_time_ms_diff,
    s.waiting_tasks_count as slow_waiting_tasks_count,
    f.waiting_tasks_count as fast_waiting_tasks_count,
    s.waiting_tasks_count - f.waiting_tasks_count as waiting_tasks_count_diff
from
    slow s
    inner join
    fast f
        on s.ServerName = f.ServerName
        and s.wait_type = f.wait_type
order by
    slow_wait_time_ms desc;

PRINT '==== Who (Slow) ====';
select
    'BlitzWho Slow' as Report, CheckDate, ServerName, elapsed_time, session_id, database_name, query_text,
    cached_parameter_info, live_parameter_info, query_cost, status, wait_info, wait_resource, top_session_waits,
    blocking_session_id, open_transaction_count, is_implicit_transaction, nt_domain, host_name, login_name,
    nt_user_name, program_name, fix_parameter_sniffing, client_interface_name, login_time, start_time, request_time,
    request_cpu_time, request_logical_reads, request_writes, request_physical_reads, session_cpu, session_logical_reads,
    session_physical_reads, session_writes, tempdb_allocations_mb, memory_usage, estimated_completion_time,
    percent_complete, deadlock_priority, transaction_isolation_level, degree_of_parallelism, last_dop, min_dop, max_dop,
    last_grant_kb, min_grant_kb, max_grant_kb, last_used_grant_kb, min_used_grant_kb, max_used_grant_kb,
    last_ideal_grant_kb, min_ideal_grant_kb, max_ideal_grant_kb, last_reserved_threads, min_reserved_threads,
    max_reserved_threads, last_used_threads, min_used_threads, max_used_threads, grant_time, requested_memory_kb,
    grant_memory_kb, is_request_granted, required_memory_kb, query_memory_grant_used_memory_kb, ideal_memory_kb,
    is_small, timeout_sec, resource_semaphore_id, wait_order, wait_time_ms, next_candidate_for_memory_grant,
    target_memory_kb, max_target_memory_kb, total_memory_kb, available_memory_kb, granted_memory_kb,
    query_resource_semaphore_used_memory_kb, grantee_count, waiter_count, timeout_error_count, forced_grant_count,
    workload_group_name, resource_pool_name, context_info, query_hash, query_plan_hash, sql_handle, plan_handle,
    statement_start_offset, statement_end_offset, JoinKey
from
    BlitzWho
where
    CheckDate = @SlowTime
order by
    elapsed_time desc;

PRINT '==== Who (Fast) ====';
select
    'BlitzWho Fast' as Report, CheckDate, ServerName, elapsed_time, session_id, database_name, query_text,
    cached_parameter_info, live_parameter_info, query_cost, status, wait_info, wait_resource, top_session_waits,
    blocking_session_id, open_transaction_count, is_implicit_transaction, nt_domain, host_name, login_name,
    nt_user_name, program_name, fix_parameter_sniffing, client_interface_name, login_time, start_time, request_time,
    request_cpu_time, request_logical_reads, request_writes, request_physical_reads, session_cpu, session_logical_reads,
    session_physical_reads, session_writes, tempdb_allocations_mb, memory_usage, estimated_completion_time,
    percent_complete, deadlock_priority, transaction_isolation_level, degree_of_parallelism, last_dop, min_dop, max_dop,
    last_grant_kb, min_grant_kb, max_grant_kb, last_used_grant_kb, min_used_grant_kb, max_used_grant_kb,
    last_ideal_grant_kb, min_ideal_grant_kb, max_ideal_grant_kb, last_reserved_threads, min_reserved_threads,
    max_reserved_threads, last_used_threads, min_used_threads, max_used_threads, grant_time, requested_memory_kb,
    grant_memory_kb, is_request_granted, required_memory_kb, query_memory_grant_used_memory_kb, ideal_memory_kb,
    is_small, timeout_sec, resource_semaphore_id, wait_order, wait_time_ms, next_candidate_for_memory_grant,
    target_memory_kb, max_target_memory_kb, total_memory_kb, available_memory_kb, granted_memory_kb,
    query_resource_semaphore_used_memory_kb, grantee_count, waiter_count, timeout_error_count, forced_grant_count,
    workload_group_name, resource_pool_name, context_info, query_hash, query_plan_hash, sql_handle, plan_handle,
    statement_start_offset, statement_end_offset, JoinKey
from
    BlitzWho
where
    CheckDate = @FastTime
order by
    elapsed_time desc;
