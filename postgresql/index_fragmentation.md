# Index Fragmentation

Consider rebuilding an index when its 20% or more fragmented.

1. Create the [pgstatstuple](https://www.postgresql.org/docs/13/pgstattuple.html) extension.

    ```sql
    create extension if not exists pgstattuple;
    ```

2. List the indexes having 20% or more fragmentation.

    ```sql
    select
        r.relname as table_name,
        i.relname as index_name,
        stats.leaf_fragmentation,
        i.reltuples as estimated_rows,
        stats.tree_level,
        stats.index_size,
        pg_size_pretty(stats.index_size) as index_size_pretty,
        stats.root_block_no,
        stats.internal_pages,
        stats.leaf_pages,
        stats.empty_pages,
        stats.deleted_pages,
        stats.avg_leaf_density,
        'reindex index concurrently ' || i.relname || ';' as index_rebuild
    from
        pg_index ix
        inner join
        pg_class r
            on r.oid = ix.indrelid
        inner join
        pg_class i
            on i.oid = ix.indexrelid
        left join lateral
        pgstatindex(i.oid) stats
            on true
    where
        r.relkind = 'r'
    and
        i.relkind = 'i'
    and
        i.reltuples > 1000
    and
        stats.leaf_fragmentation >= 20
    order by
        stats.leaf_fragmentation desc;
    ```

    _NOTE: Concurrent index rebuilds is available in PostgreSQL 12 and later._

