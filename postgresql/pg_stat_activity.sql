select
    datid,
    datname,
    pid,
    pg_blocking_pids(pid) as blocked_by,
    leader_pid,
    state,
    usesysid,
    usename,
    application_name,
    client_addr,
    client_hostname,
    backend_type,
    query_start,
    (((date_part('day', now()::timestamp - query_start) * 24 +
      date_part('hour', now()::timestamp - query_start)) * 60 +
      date_part('minute', now()::timestamp - query_start)) * 60 +
      date_part('second', now()::timestamp - query_start))::numeric(16,3) as query_secs,
    xact_start,
    (((date_part('day', now()::timestamp - xact_start) * 24 +
      date_part('hour', now()::timestamp - xact_start)) * 60 +
      date_part('minute', now()::timestamp - xact_start)) * 60 +
      date_part('second', now()::timestamp - xact_start))::numeric(16,3) as xact_secs,
    wait_event_type,
    wait_event,
    backend_xid,
    backend_xmin,
    age(backend_xmin) as xmin_age,
    query_id,
    query
from
    pg_stat_activity
where
    pid != pg_backend_pid()
and
    state in('active', 'idle in transaction')
order by
    query_secs desc nulls last;
