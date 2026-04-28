select
    activity.pid,
    activity.datid,
    activity.datname,
    activity.state,
    activity.usesysid,
    activity.usename,
    activity.application_name,
    activity.client_addr,
    activity.client_hostname,
    activity.query_start,
    ((date_part('day', now()::timestamp - activity.query_start) * 24 +
      date_part('hour', now()::timestamp - activity.query_start)) * 60 +
      date_part('minute', now()::timestamp - activity.query_start)) * 60 +
      date_part('second', now()::timestamp - activity.query_start) as query_secs,
    activity.xact_start,
    ((date_part('day', now()::timestamp - activity.xact_start) * 24 +
      date_part('hour', now()::timestamp - activity.xact_start)) * 60 +
      date_part('minute', now()::timestamp - activity.xact_start)) * 60 +
      date_part('second', now()::timestamp - activity.xact_start) as xact_secs,
    activity.wait_event_type,
    activity.wait_event,
    activity.query,
    ' -> ' as is_blocked_by,
    blocker.datid as blocked_datid,
    blocker.datname as blocked_datname,
    blocker.pid as blocking_pid,
    blocker.state as blocked_state,
    blocker.usesysid as blocked_usesysid,
    blocker.usename as blocked_usename,
    blocker.application_name as blocked_application_name,
    blocker.client_addr as blocked_client_addr,
    blocker.client_hostname as blocked_client_hostname,
    blocker.query_start as blocked_query_start,
    ((date_part('day', now()::timestamp - blocker.query_start) * 24 +
      date_part('hour', now()::timestamp - blocker.query_start)) * 60 +
      date_part('minute', now()::timestamp - blocker.query_start)) * 60 +
      date_part('second', now()::timestamp - blocker.query_start) as blocked_query_secs,
    blocker.xact_start as blocked_xact_start,
    ((date_part('day', now()::timestamp - blocker.xact_start) * 24 +
      date_part('hour', now()::timestamp - blocker.xact_start)) * 60 +
      date_part('minute', now()::timestamp - blocker.xact_start)) * 60 +
      date_part('second', now()::timestamp - blocker.xact_start) as blocked_xact_secs,
    blocker.wait_event_type as blocked_wait_event_type,
    blocker.wait_event as blocked_wait_event,
    blocker.query as blocked_sql
from
    pg_stat_activity activity
    left join
    pg_stat_activity blocker
        on blocker.pid = any(pg_blocking_pids(activity.pid))
where
    activity.pid != pg_backend_pid()
and
    activity.state in('active', 'idle in transaction')
and
    (
        activity.query_start <= now() - interval '10 seconds'
        or
        activity.xact_start <= now() - interval '10 seconds'
    )
order by
    query_secs desc;
