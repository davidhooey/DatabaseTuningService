if object_id('dbo.sp_stats_logger') is null
    exec ('create procedure dbo.sp_stats_logger as return 0;');
go

alter procedure dbo.sp_stats_logger
    @help tinyint = 0,
    @output_database nvarchar(256) = null,
    @output_schema nvarchar(256) = null,
    @output_table nvarchar(256) = null,
    @source_database nvarchar(256) = null,
    @source_schema nvarchar(256) = null,
    @retention_days int = 14,
    @version varchar(30) = null output,
    @version_check_mode bit = 0
as
begin
    set nocount on;
    set statistics xml off;
    set transaction isolation level read uncommitted;

    select @version = '20260108';

    if(@version_check_mode = 1)
    begin
        print @version;
        return;
    end;

    if @help = 1
    begin
        print '
sp_stats_logger: Logs statistics updates for a specific database/schema.

Overview

1. Validates or creates the target output table.
2. Snapshots current stats into a temp table.
3. Merges into history only if `last_updated` has changed.
4. Cleans up old history based on @retention_days.

Usage

1. Create a database to host this procedure and the stats logging table. (e.g. DBA)
2. Run this script in the database specified in the previous step.
3. Create a SQL Server Agent job to execute the sp_stats_logger procedure every hour.

    exec sp_stats_logger
        @output_database = ''DBA'',
        @output_schema = ''dbo'',
        @output_table = ''stats_logger'',
        @source_database = ''MyDatabase'',
        @source_schema = ''dbo''
        @retention_days = 14;
';
        return;
    end; /* @Help = 1 */

    declare @full_output_table nvarchar(512) = quotename(@output_database) + '.' + quotename(@output_schema) + '.' + quotename(@output_table);
    declare @dynamic_sql nvarchar(max);
    declare @check_date datetime = getdate();
    declare @rows_inserted int = 0;
    declare @rows_deleted int = 0;

    set @dynamic_sql = N'
    if object_id(''' + @full_output_table + ''') is null
    begin
        create table ' + @full_output_table + ' (
            check_date datetimeoffset not null,
            object_database nvarchar(256),
            object_schema nvarchar(256),
            object_name nvarchar(256),
            column_name nvarchar(256),
            statistics_name nvarchar(256),
            last_updated datetime2,
            rows bigint,
            rows_sampled bigint,
            modification_counter bigint,
            auto_created bit,
            user_created bit,
            no_recompute bit,
            steps int,
            unfiltered_rows bigint,
            has_filter bit,
            filter_definition nvarchar(max)
        );
        create clustered index check_date_idx on ' + @full_output_table + '(check_date);
    end;';
    exec sp_executesql @dynamic_sql;

    create table #stats_logger_snapshot (
        object_schema nvarchar(256),
        object_name nvarchar(256),
        column_name nvarchar(256),
        statistics_name nvarchar(256),
        last_updated datetime2,
        rows bigint,
        rows_sampled bigint,
        modification_counter bigint,
        auto_created bit,
        user_created bit,
        no_recompute bit,
        steps int,
        unfiltered_rows bigint,
        has_filter bit,
        filter_definition nvarchar(max)
    );

    set @dynamic_sql = N'use ' + quotename(@source_database) + N';
    select
        sch.name,
        t.name,
        c.name,
        s.name,
        sp.last_updated,
        sp.rows,
        sp.rows_sampled,
        sp.modification_counter,
        s.auto_created,
        s.user_created,
        s.no_recompute,
        sp.steps,
        sp.unfiltered_rows,
        s.has_filter,
        s.filter_definition
    from
        sys.stats as s
        cross apply
        sys.dm_db_stats_properties(s.object_id, s.stats_id) as sp
        inner join
        sys.stats_columns as sc
            on s.object_id = sc.object_id
            and s.stats_id = sc.stats_id
        inner join
        sys.tables as t
            on t.object_id = s.object_id
        inner join
        sys.schemas as sch
            on sch.schema_id = t.schema_id
        inner join
        sys.columns as c
            on sc.object_id = c.object_id
            and sc.column_id = c.column_id
    where
        sch.name <> ''sys'' '
    + isnull(N' and sch.name = ''' + @source_schema + '''', N'');

    insert into #stats_logger_snapshot
    exec sp_executesql @dynamic_sql;

    set @dynamic_sql = N'
    insert into ' + @full_output_table + N' (
        check_date, object_database, object_schema, object_name, column_name, statistics_name,
        last_updated, rows, rows_sampled, modification_counter, auto_created,
        user_created, no_recompute, steps, unfiltered_rows, has_filter, filter_definition
    )
    select
        @check_date, @source_database, s.object_schema, s.object_name, s.column_name, s.statistics_name,
        s.last_updated, s.rows, s.rows_sampled, s.modification_counter, s.auto_created,
        s.user_created, s.no_recompute, s.steps, s.unfiltered_rows, s.has_filter, s.filter_definition
    from
        #stats_logger_snapshot s
    where
        not exists (
        select 1
        from ' + @full_output_table + N' hist
        where hist.object_database = @source_database
        and hist.object_schema = s.object_schema
        and hist.object_name = s.object_name
        and hist.statistics_name = s.statistics_name
        and hist.column_name = s.column_name
        and (hist.last_updated = s.last_updated or (hist.last_updated is null and s.last_updated is null))
    );
    set @rows_inserted = @@rowcount;';

    exec sp_executesql @dynamic_sql,
         N'@check_date datetimeoffset, @source_database nvarchar(256), @rows_inserted int output',
         @check_date, @source_database, @rows_inserted output;

    set @dynamic_sql = N'delete from ' + @full_output_table +
                      N' where check_date < dateadd(day, -' + cast(@retention_days as nvarchar(10)) + ', getdate());
                      set @rows_deleted = @@rowcount;';
    exec sp_executesql @dynamic_sql, N'@rows_deleted int output', @rows_deleted output;

    select
        @check_date as check_date,
        @source_database as source_database,
        @source_schema as source_schema,
        @rows_inserted as new_stats_logged,
        @rows_deleted as old_records_purged;

    drop table #stats_logger_snapshot;
end;
go
