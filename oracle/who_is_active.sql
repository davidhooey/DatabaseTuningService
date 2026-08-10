with active_and_blocking as
(
    select
        s.sid,
        s.serial#,
        s.username,
        s.machine,
        s.program,
        s.sql_id,
        s.prev_sql_id,
        s.last_call_et,
        s.blocking_session as blocked_by,
        nvl(s.event, 'cpu') as current_wait,
        s.status
    from
        v$session s
    where
        s.type = 'USER'
    and
        s.sid != sys_context('userenv', 'sid')
    and
    (
        s.status = 'ACTIVE'
        or s.blocking_session is not null
        or s.sid in (select blocking_session from v$session where blocking_session is not null)
    )
),
execution_waits as
(
    select
        ash.session_id as sid,
        ash.session_serial# as serial#,
        nvl(ash.event, 'cpu') as wait_event,
        count(*) as time_s
    from
        v$active_session_history ash
        inner join
        active_and_blocking ce
            on ash.session_id = ce.sid
            and ash.session_serial# = ce.serial#
            and ash.sample_time >= sysdate - (ce.last_call_et / 86400)
    group by
        ash.session_id,
        ash.session_serial#,
        nvl(ash.event, 'cpu')
),
wait_profiles as
(
    select
        sid,
        serial#,
        listagg(wait_event || ' (' || time_s || 's)', ', ') within group (order by time_s desc) as wait_profile
    from
        execution_waits
    group by
        sid,
        serial#
)
select
    to_char(sysdate, 'YYYY-MM-DD HH24:MI:SS') as current_time,
    ce.username,
    ce.sid,
    ce.serial#,
    ce.status,
    ce.machine,
    ce.program,
    ce.blocked_by,
    ce.sql_id,
    ce.prev_sql_id,
    ce.last_call_et as active_seconds,
    ce.current_wait,
    nvl(wp.wait_profile, 'no history / < 1s') as historical_waits,
    substr(sqla.sql_text, 1, 100) as sql_text
from
    active_and_blocking ce
    left join
    wait_profiles wp
        on ce.sid = wp.sid
        and ce.serial# = wp.serial#
    left join
    v$sqlarea sqla
        on ce.sql_id = sqla.sql_id
order by
    ce.blocked_by desc nulls last,
    ce.last_call_et desc;
