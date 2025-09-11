/*
 * Table DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('TABLE', 'TABLE_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('TABLE', 'TABLE_NAME', 'SCHEMA_NAME') from dual;

-- All Tables in Current Schema
select dbms_metadata.get_ddl('TABLE', table_name)
from user_tables
where table_name not like 'SYS\_%' escape '\'
order by table_name;

/*
 * Index DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('INDEX', 'INDEX_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('INDEX', 'INDEX_NAME', 'SCHEMA_NAME') from dual;

-- All Indexes in Current Schema
select dbms_metadata.get_ddl('INDEX', index_name)
from user_indexes
order by index_name;

/*
 * Sequence DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('SEQUENCE', 'SEQUENCE_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('SEQUENCE', 'SEQUENCE_NAME', 'SCHEMA_NAME') from dual;

-- All Sequences in Current Schema
select dbms_metadata.get_ddl('SEQUENCE', sequence_name)
from user_sequences
order by sequence_name;

/*
 * View DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('VIEW', 'VIEW_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('VIEW', 'VIEW_NAME', 'SCHEMA_NAME') from dual;

-- All Views in Current Schema
select dbms_metadata.get_ddl('VIEW', view_name)
from user_views
order by view_name;

/*
 * Trigger DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('TRIGGER', 'TRIGGER_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('TRIGGER', 'TRIGGER_NAME', 'SCHEMA_NAME') from dual;

-- All Triggers in Current Schema
select dbms_metadata.get_ddl('TRIGGER', trigger_name)
from user_triggers
order by trigger_name;

/*
 * Procedure DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('PROCEDURE', 'PROCEDURE_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('PROCEDURE', 'PROCEDURE_NAME', 'SCHEMA_NAME') from dual;

-- All Procedures in Current Schema
select dbms_metadata.get_ddl('PROCEDURE', object_name)
from user_procedures
where object_type = 'PROCEDURE'
order by object_name;

/*
 * Functions DDL
 */

-- Current Schema
select dbms_metadata.get_ddl('FUNCTION', 'FUNCTION_NAME') from dual;

-- Other Schema
select dbms_metadata.get_ddl('FUNCTION', 'FUNCTION_NAME', 'SCHEMA_NAME') from dual;

-- All Functions in Current Schema
select dbms_metadata.get_ddl('FUNCTION', object_name)
from user_procedures
where object_type = 'FUNCTION'
order by object_name;
