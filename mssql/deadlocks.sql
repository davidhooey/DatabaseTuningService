with DeadlocksRaw as
(
    select event_xml = cast(event_data as xml)
    from sys.fn_xe_file_target_read_file('system_health*.xel',null, null, null)
    where object_name = 'xml_deadlock_report'
),
DeadlocksParsed as
(
    select
        DeadlockTime = event_xml.value('(event/@timestamp)[1]', 'datetime2'),
        DeadlockGraph = event_xml.query('(event/data/value/deadlock)[1]'),
        DatabaseId = event_xml.value('(event/data/value/deadlock/process-list/process/@currentdb)[1]', 'int'),
        VictimProcessId = event_xml.value('(event/data/value/deadlock/victim-list/victimProcess/@id)[1]', 'varchar(50)'),
        LoginName = event_xml.value('(event/data/value/deadlock/process-list/process/@loginname)[1]', 'nvarchar(256)'),
        ApplicationName = event_xml.value('(event/data/value/deadlock/process-list/process/@clientapp)[1]', 'nvarchar(256)')
    from
        DeadlocksRaw
)
select
    d.DeadlockTime,
    db.name AS DatabaseName,
    d.DatabaseId,
    d.VictimProcessId,
    d.LoginName,
    d.ApplicationName,
    d.DeadlockGraph
from
    DeadlocksParsed d
    left join
    sys.databases db
        on db.database_id = d.DatabaseId
where
    db.name = 'DatabaseName'
order by
    d.DeadlockTime desc;
