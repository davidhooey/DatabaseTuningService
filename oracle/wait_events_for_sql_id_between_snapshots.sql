-- DBA_HIST_SESS_HISTORY
select
    sql_id,
    event,
    time_waited,
    case when time_waited = 0 then
        0
    else
        round(time_waited*100 / sum(time_waited) Over(), 2)
    end percentage
from
(
    select
        sql_id,
        event,
        sum(time_waited) time_waited
    from
        dba_hist_active_sess_history
    where
        sql_id = 'SQL_ID'
    and
       snap_id between START_SNAP_ID and END_SNAP_ID
    group by
        sql_id,
        event
)
order by
    time_waited desc;
