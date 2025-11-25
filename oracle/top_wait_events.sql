with system_time_metrics as
(
    select
        e.event as name,
        e.time_waited / 100 as time_s
    from
        v$system_event e
        inner join
        v$event_name n
            on n.name = e.event
    where
        n.wait_class <> 'Idle'
    and
        e.time_waited > 0

    union all

    select
        'server CPU' as name,
        sum(value / 1000000) as time_s
    from
        v$sys_time_model
    where
        stat_name in ('background cpu time', 'DB CPU')
)
select
    name,
    round(time_s, '2') as time_s,
    round(ratio_to_report(time_s) over () * 100, 2) as percentage
from
    system_time_metrics
order by
    time_s desc;
