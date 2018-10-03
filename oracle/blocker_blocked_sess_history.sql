select
    -- Snapshot ID
    blocker.snap_id           as snap_id,

    -- Sample ID and Time
    blocker.sample_id         as sample_id,
    blocker.sample_time       as sample_time,

    -- Session causing the block
    blocker.instance_number   as blocker_instance_number,
    blocker.session_id        as blocker_sid,
    blocker.session_serial#   as blocker_serial#,
    blocker.session_state     as blocker_session_state,
    blocker.user_id           as blocker_username,
    blocker.machine           as blocker_machine,
    blocker.program           as blocker_program,
    blocker.sql_id            as blocker_sql_id,
    blocker.sql_child_number  as blocker_sql_child_number,

    ' -> '                    as is_blocking,

    -- Sesssion being blocked
    blocked.instance_number   as blocked_instance_number,
    blocked.session_id        as blocked_sid,
    blocked.session_serial#   as blocked_serial#,
    blocked.session_state     as blocked_session_state,
    blocked.event             as blocked_event,
    blocked.user_id           as blocked_username,
    blocked.machine           as blocked_machine,
    blocked.program           as blocked_program,
    blocked.blocking_session  as blocked_blocking_session,
    blocked.sql_id            as blocked_sql_id,
    blocked.sql_child_number  as blocked_sql_child_number,
    blocked.time_waited       as blocker_time_waited,
    sys_obj.name              as blocked_table_name,
    dbms_rowid.rowid_create(
        rowid_type    => 1,
        object_number => blocked.current_obj#,
        relative_fno  => blocked.current_file#,
        block_number  => blocked.current_block#,
        row_number    => blocked.current_row#
    )                         as blocked_rowid,

    -- Blocker * Blocked SQL Text
    blocker_sql.sql_text      as blocker_sql_text,
    blocked_sql.sql_text      as blocked_sql_text
from
    dba_hist_active_sess_history blocker
    inner join
    dba_hist_active_sess_history blocked
        on blocker.session_id = blocked.blocking_session
    inner join
    sys.obj$ sys_obj
        on sys_obj.obj# = blocked.current_obj#
    left outer join
    v$sql blocked_sql
        on blocked_sql.sql_id = blocked.sql_id
        and blocked_sql.child_number = blocked.sql_child_number
    left outer join
    v$sql blocker_sql
        on blocker_sql.sql_id = blocker.sql_id
        and blocker_sql.child_number = blocker.sql_child_number
where
    blocker.snap_id between BEGIN_SNAP_ID and END_SNAP_ID
and
    blocked.sql_id = 'SQL_ID'
order by
    sample_id;
