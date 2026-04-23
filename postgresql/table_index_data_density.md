# Table and Index Data Density

Routine vacuuming can free space but sometimes it may still be not enough. If
table or index files have grown in size, vacuum can clean up some space within
pages, but it can rarely reduce the number of pages. The reclaimed space can
only be returned to the operating system if several empty pages appear at the
very end of the file, which does not happen too often.

An excessive size can lead to unpleasant consequences:

* Full table (or index) scan will take longer.
* A bigger buffer cache may be required (pages are cached as a whole, so data density decreases).
* B-trees can get an extra level, which slows down index access.
* Files take up extra space on disk and in backups.

A low data density of a table or index will benefit from a full rebuild using `vacuum full table_name`.

## Create the [pgstattuple](https://www.postgresql.org/docs/13/pgstattuple.html) extension.

```sql
create extension if not exists pgstattuple
```

## Table Data Density

```sql
select * from pgstattuple('table_name');
```

```sql
=> select * from pgstattuple('sample_table') \gx
```

```
-[ RECORD 1 ]------+----------
table_len          | 965050368
tuple_count        | 5703312
tuple_len          | 900283576
tuple_percent      | 93.29
dead_tuple_count   | 3
dead_tuple_len     | 201
dead_tuple_percent | 0
free_space         | 4592360
free_percent       | 0.48
```

```sql
select
    c.relname as table_name,
    c.reltuples as estimated_rows,
    stats.tuple_count as row_count,
    stats.dead_tuple_count as dead_row_count,
    stats.dead_tuple_percent as dead_row_percent,
    stats.free_space as free_space,
    stats.free_percent as free_space_percent,
    pg_relation_size(c.oid) as table_size,
    pg_size_pretty(pg_relation_size(c.oid)) as table_size_pretty,
    pg_total_relation_size(c.oid) as total_table_size,
    pg_size_pretty(pg_total_relation_size(c.oid)) as total_table_size_pretty
from
    pg_class c
    left join lateral
    pgstattuple(c.oid) stats
        on true
where
    c.relkind = 'r'
and
    stats.tuple_count > 0
order by
    c.relname
```

```
-[ RECORD 1 ]-----------+-------------------------------------
table_name              | my_table
estimated_rows          | 349
row_count               | 349
dead_row_count          | 1
dead_row_percent        | 0.97
free_space              | 8796
free_space_percent      | 5.97
table_size              | 147456
table_size_pretty       | 144 kB
total_table_size        | 663552
total_table_size_pretty | 648 kB
-[ RECORD 2 ]-----------+-------------------------------------
...
```

## Index Data Density

```sql
select * from pgstatindex('sample_table_idx');
```

```sql
=> select * from pgstatindex('sample_table_idx') \gx
```

```
-[ RECORD 1 ]------+---------
version            | 4
tree_level         | 2
index_size         | 41648128
root_block_no      | 245
internal_pages     | 38
leaf_pages         | 5045
empty_pages        | 0
deleted_pages      | 0
avg_leaf_density   | 90.19
leaf_fragmentation | 0k
```

```sql
select
    r.relname as table_name,
    i.relname as index_name,
    i.reltuples as estimated_rows,
    stats.leaf_fragmentation,
    stats.tree_level,
    stats.index_size,
    pg_size_pretty(stats.index_size) as index_size_pretty,
    stats.root_block_no,
    stats.internal_pages,
    stats.leaf_pages,
    stats.empty_pages,
    stats.deleted_pages,
    stats.avg_leaf_density
from
    pg_index ix
    inner join
    pg_class r
        on r.oid = ix.indrelid
    inner join
    pg_class i
        on i.oid = ix.indexrelid
    inner join
    pg_am am
        on i.relam = am.oid
    left join lateral
    pgstatindex(i.oid) stats
        on true
where
    r.relkind = 'r'
and
    i.relkind = 'i'
and
    i.reltuples > 0
and
    am.amname = 'btree' 
order by
    r.relname,
    i.relname
```

```
-[ RECORD 41 ]-----+----------------------------------------------
table_name         | my_table
index_name         | my_table_idx1
estimated_rows     | 349
leaf_fragmentation | 0
tree_level         | 1
index_size         | 32768
index_size_pretty  | 32 kB
root_block_no      | 3
internal_pages     | 1
leaf_pages         | 2
empty_pages        | 0
deleted_pages      | 0
avg_leaf_density   | 62.9
```
