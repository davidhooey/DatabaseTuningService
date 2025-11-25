select
    u.username as username,
    h.sql_id,
    nvl(h.event, 'ON CPU') as event,
    (count(*) * 10) as est_time_s,
    sum(h.time_waited) / 1000000 as actual_wait_s,
    round(ratio_to_report(count(*)) over () * 100, 2) as percentage
from
    dba_hist_active_sess_history h
    inner join
    dba_users u
        on h.user_id = u.user_id
where
    h.sql_id = 'SQL_ID'
and
    h.wait_class != 'Idle'
and
    u.username = 'USERNAME'
group by
    u.username,
    h.sql_id,
    h.event
order by
    percentage desc,
    est_time_s desc,
    actual_wait_s desc;
