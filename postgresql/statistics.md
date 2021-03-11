# Statistics

The query planner requires table level statistics in order to make good query
plans.
The auto vacuum process will automatically generate statistics.

## Updating Statistics

[PostgreSQL: Documentation: ANALYZE](https://www.postgresql.org/docs/13/sql-analyze.html)

Analyze all tables in current database

```sql
analyze verbose
```

Analyze a single table.

```sql
analyze verbose dauditnewcore
```

Analyze columns.

```sql
analyze verbose dauditnewcore (eventid)
analyze verbose dauditnewcore (eventid, dataid)
```

**VERBOSE enables display of progress messages.**

## default_statistics_target

Sets the maximum number of entries for the `most_common_vals` and
`histogram_bounds` or each column. The default is `100`. Raising the limit may
allow more accurate query planner estimates, however statistics generation time
will be increased.

[PostgreSQL: Documentation: Query Planning](https://www.postgresql.org/docs/13/runtime-config-query.html#GUC-DEFAULT-STATISTICS-TARGET)

Explicitly set the number of distinct values for a column.

```sql
alter table dtreecore alter column subtype set (n_distinct = 500)
```

Viewing column settings.

```sql
select
    c.relname,
    a.attname,
    a.attoptions
from
    pg_class c
    inner join
    pg_attribute a
        on c.oid = a.attrelid
where
    c.relname = 'table_name'
order by
    c.relname,
    a.attname;
```

## Viewing Statistics

The view `pg_stats` provides access to the information stored in the  `pg_statistic` catalog.

[PostgreSQL: Documentation: pg_stats](https://www.postgresql.org/docs/current/view-pg-stats.html)

Show statistics for a single table.

```sql
select * from pg_stats where tablename = 'table_name'
```

Show statistics for all tables in a schema.

```sql
select * from pg_stats where schemaname = 'public' order by tablename, attname
```
