-- Shared Pool
select
    sql_id,
    nvl(event, 'ON CPU') as event,
    count(*) as est_time_s,
    sum(time_waited) / 1000000 as actual_wait_s,
    round(ratio_to_report(count(*)) over () * 100, 2) as percentage
from
    v$active_session_history
where
    sql_id = 'SQL_ID'
and
    wait_class != 'Idle'
group by
    sql_id,
    event
order by
    percentage desc,
    est_time_s desc,
    actual_wait_s desc;

-- AWR
select
    sql_id,
    nvl(event, 'ON CPU') as event,
    (count(*) * 10) as est_time_s,
    sum(time_waited) / 1000000 as actual_wait_s,
    round(ratio_to_report(count(*)) over () * 100, 2) as percentage
from
    dba_hist_active_sess_history
where
    sql_id = '4uay81budkfkz'
and
    wait_class != 'Idle'
and
    snap_id between BEGIN_SNAP_ID and END_SNAP_ID
group by
    sql_id,
    event
order by
    percentage desc,
    est_time_s desc,
    actual_wait_s desc;
