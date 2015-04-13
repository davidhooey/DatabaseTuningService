with waits as
(
    select
        wait_type,
        wait_time_ms / 1000.0 as wait_time_sec,
        100.0 * wait_time_ms / sum(wait_time_ms) over() as percentage
    from
        sys.dm_os_wait_stats
    where
        wait_type not in(
            'CLR_SEMAPHORE', 'LAZYWRITER_SLEEP',
            'RESOURCE_QUEUE', 'SLEEP_TASK',
            'SLEEP_SYSTEMTASK',
            'SQLTRACE_BUFFER_FLUSH', 'WAITFOR',
            'LOGMGR_QUEUE', 'CHECKPOINT_QUEUE'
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
