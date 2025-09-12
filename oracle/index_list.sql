select
    ui.table_name,
    ui.index_name,
    ui.uniqueness,
    listagg(uic.column_name, ',') within group (order by uic.column_position) as index_columns,
    ui.index_type,
    ui.tablespace_name,
    ui.status,
    dbms_metadata.get_ddl('INDEX', ui.index_name) index_ddl
from
    user_indexes ui
    inner join
    user_ind_columns uic
        on ui.index_name = uic.index_name
where
    not exists (select 1 from user_recyclebin where object_name = ui.index_name)
group by
    ui.table_name,
    ui.index_name,
    ui.uniqueness,
    ui.index_type,
    ui.tablespace_name,
    ui.status
order by
    ui.table_name,
    ui.index_name;
