with waits as
(
    select
        wait_type,
        wait_time_ms / 1000.0 as wait_time_sec,
        100.0 * wait_time_ms / sum(wait_time_ms) over() as percentage
    from
        sys.dm_os_wait_stats
    where
        wait_type not in (
            'CLR_SEMAPHORE',    'LAZYWRITER_SLEEP',
            'RESOURCE_QUEUE',   'SQLTRACE_BUFFER_FLUSH',
            'SLEEP_TASK',       'SLEEP_SYSTEMTASK',
            'WAITFOR',          'HADR_FILESTREAM_IOMGR_IOCOMPLETION',
            'CHECKPOINT_QUEUE', 'REQUEST_FOR_DEADLOCK_SEARCH',
            'XE_TIMER_EVENT',   'XE_DISPATCHER_JOIN',
            'LOGMGR_QUEUE',     'FT_IFTS_SCHEDULER_IDLE_WAIT',
            'BROKER_TASK_STOP', 'CLR_MANUAL_EVENT',
            'CLR_AUTO_EVENT',   'DISPATCHER_QUEUE_SEMAPHORE',
            'TRACEWRITE',       'XE_DISPATCHER_WAIT',
            'BROKER_TO_FLUSH',  'BROKER_EVENTHANDLER',
            'FT_IFTSHC_MUTEX',  'SQLTRACE_INCREMENTAL_FLUSH_SLEEP',
            'DIRTY_PAGE_POLL',  'SP_SERVER_DIAGNOSTICS_SLEEP'
        )
)
select
    wait_type,
    cast(wait_time_sec as decimal(12,2)) as wait_time_sec,
    cast(percentage as decimal(12,2)) as wait_time_percentage
from
    waits
where
    percentage > 1
order by
    wait_time_sec desc;
