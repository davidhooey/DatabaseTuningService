with recursive lock_tree as
(
    select
        pid,
        pg_blocking_pids(pid) as blockers,
        1 as depth,
        array[pid] as path
    from
        pg_stat_activity
    where
        pid in (select distinct unnest(pg_blocking_pids(p.pid)) from pg_stat_activity p)
    and
        (pg_blocking_pids(pid) = '{}' or pg_blocking_pids(pid) is null)

    union all

    select
        a.pid,
        pg_blocking_pids(a.pid) as blockers,
        t.depth + 1 as depth,
        t.path || a.pid as path
    from
        pg_stat_activity a
        join
        lock_tree t
            on t.pid = any(pg_blocking_pids(a.pid))
    where
        not (a.pid = any(t.path))
)
select
    repeat('  ', t.depth - 1) || a.pid as tree_pid,
    t.depth,
    pg_blocking_pids(a.pid) as blocked_by,
    a.usename as username,
    a.datname as database,
    a.application_name,
    a.client_addr as client_ip,
    a.client_hostname as client_hostname,
    a.state,
    a.query_start,
    (((date_part('day', now()::timestamp - a.query_start) * 24 +
      date_part('hour', now()::timestamp - a.query_start)) * 60 +
      date_part('minute', now()::timestamp - a.query_start)) * 60 +
      date_part('second', now()::timestamp - a.query_start))::numeric(16,3) as query_secs,
    a.xact_start,
    (((date_part('day', now()::timestamp - a.xact_start) * 24 +
      date_part('hour', now()::timestamp - a.xact_start)) * 60 +
      date_part('minute', now()::timestamp - a.xact_start)) * 60 +
      date_part('second', now()::timestamp - a.xact_start))::numeric(16,3) as xact_secs,
    a.wait_event_type,
    a.wait_event,
    a.backend_xid,
    a.backend_xmin,
    age(a.backend_xmin) as xmin_age,
    a.query_id,
    a.query
from
    lock_tree t
    join
    pg_stat_activity a
        on t.pid = a.pid
order by
    t.path;
