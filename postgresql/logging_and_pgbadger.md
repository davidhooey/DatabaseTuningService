# Logging and pgBadger

Log PostgreSQL activity for SQL performance, auto vacuum, checkpoints,
connections, disconnect, locking and temp files.

Generate a analysis report using pgBadger.

## Configure Logging Setting

By default the PostgreSQL logs are generated within the cluster's `data`
directory. Having the logs files within the `data` directory will increase the
size of the backups. Consider placing the logs in a dedicated directory
outside of the `data` directory. To do so, specify an absolute path for the
`log_directory` setting.

The `log_filename` format will create rolling logs based on the week day and
hour. With this rotation any hour within the past week can be analyzed.

```text
postgresql_3_Wed_23.log
postgresql_4_Thu_00.log
...
postgresql_4_Thu_08.log
postgresql_4_Thu_09.log
```

```sql
alter system set log_autovacuum_min_duration = 0;
alter system set log_checkpoints = on;
alter system set log_connections = on;
alter system set log_directory = '/path/to/log/directory';
alter system set log_disconnections = on;
alter system set log_duration = off;
alter system set log_error_verbosity = default;
alter system set log_filename = 'postgresql_%w_%a_%H.log';
alter system set log_line_prefix = '%t [%p]: [%l] %quser=%u,db=%d,app=%a,client=%h '
alter system set log_lock_waits = on;
alter system set log_min_duration_statement = 0;
alter system set log_statement = none;
alter system set log_temp_files = 0;
alter system set logging_collector = on;
```

## Restart/Reload PostgreSQL

The `logging_collector` setting is the only log setting requiring a restart.
All other log settings can be reloaded.

Reload:

```bash
pg_ctl -D /var/lib/pgsql/10/data reload
```

Restart:

```bash
pg_ctl -D /var/lib/pgsql/10/data stop
pg_ctl -D /var/lib/pgsql/10/data start
```

## Install pgBadger

1. sudo yum install perl-devel
2. Download the latest tar ball from [pgBadger Releases](https://github.com/darold/pgbadger/releases).
3. tar xzf v11.x.tar.gz
4. cd pgbadger-11.x/
5. perl Makefile.PL
6. make && sudo make install

## Generating pgBadger Report

```bash
pgbadger --dbname cs16211 --top 50 --title cs16211 --outdir /var/lib/pgsql/10/pg_reports --outfile pgBadger_cs16211_20210203.html /var/lib/pgsql/10/pg_logs/postgresql-2021-02-03_104631.log
```
