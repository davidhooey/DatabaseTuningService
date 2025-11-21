use ApplicationDatabase;

with index_details as
(
    select
        t.name as table_name,
        i.name as index_name,
        i.type_desc,
        i.is_primary_key,
        i.is_unique,
        c.name as index_column,
        ic.index_column_id,
        ic.is_included_column
    from
        sys.indexes i
        inner join
        sys.index_columns ic
            on i.object_id = ic.object_id
            and i.index_id = ic.index_id
        inner join
        sys.columns c
            on ic.object_id = c.object_id
            and ic.column_id = c.column_id
        inner join
        sys.tables t
            on i.object_id = t.object_id
    where
        i.index_id > 0
),
index_agg as
(
    select
        table_name,
        index_name,
        type_desc as index_type,
        max(cast(is_primary_key as int)) as is_primary_key,
        max(cast(is_unique as int)) as is_unique,
        string_agg(case when is_included_column = 0 then index_column end, ', ') within group (order by index_column_id) as index_columns,
        string_agg(case when is_included_column = 1 then index_column end, ', ') within group (order by index_column_id) as included_columns
    from
        index_details
    group by
        table_name,
        index_name,
        type_desc
)
select
    table_name,
    index_name,
    index_columns,
    included_columns,
    index_type,
    is_primary_key,
    is_unique,
    'create ' +
    case when is_unique = 1 then 'unique ' else '' end + lower(index_type) collate database_default + ' index ' + index_name collate database_default + ' on ' + table_name collate database_default + ' (' + index_columns collate database_default + ')' +
    case when included_columns is not null then ' include (' + included_columns collate database_default + ')' else '' end as create_index_ddl
from
    index_agg
/* where table_name in ('TABLE1', 'TABLE2') */
order by
    table_name,
    index_name;
