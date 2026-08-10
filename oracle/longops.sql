select
    sid,
    serial#,
    opname,
    target,
    sofar,
    totalwork,
    units,
    elapsed_seconds,
    time_remaining,
    message
from
    v$session_longops
where
    time_remaining > 0;
