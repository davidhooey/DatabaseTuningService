# First Responder Kit

The SQL Server First Responder Kit is a set of open source stored procedures to
help troubleshoot SQL Server performance issues. The stored procedures can be
scheduled to run to store performance data in to a set of tables.

## Installation

1. Go to the GitHub repository and select the latest version tag to ensure you
   are viewing the most recent release.

    [https://github.com/BrentOzarULTD/SQL-Server-First-Responder-Kit/releases](https://github.com/BrentOzarULTD/SQL-Server-First-Responder-Kit/releases)

2. If the Query Store is being used, copy the contents of the
   `Install-Core-Blitz-With-Query-Store.sql` script. If the Query Store is not
   being used, copy the contents of `Install-Core-Blitz-No-Query-Store.sql`.

3. In SQL Server Management Studio (SSMS) paste the contents of the script into
   a new query window and run the script in the master database. This will
   create a bunch `sp_Blitz*` stored procedures.

4. At this point the First Responder Kit is installed and ready to use. For
   example, to determine why SQL Server is slow right now, the following will
   return the top queries, top wait events and perfmon counters.

    ```sql
    execute sp_BlitzFirst @ExpertMode = 1;
    ```

## Collect Performance Data

### Collecting

1. Create a new database named `FirstResponderKit`.

2. Create a SQL Server Agent job that runs the following statement every 15
   minutes.

    ```sql
    execute sp_BlitzFirst
        @OutputDatabaseName = 'FirstResponderKit',
        @OutputSchemaName = 'dbo',
        @OutputTableName = 'BlitzFirst',
        @OutputTableNameFileStats = 'BlitzFirst_FileStats',
        @OutputTableNamePerfmonStats = 'BlitzFirst_PerfmonStats',
        @OutputTableNameWaitStats = 'BlitzFirst_WaitStats',
        @OutputTableNameBlitzCache = 'BlitzCache',
        @OutputTableNameBlitzWho = 'BlitzWho',
        @OutputTableRetentionDays = 30,
        @ExpertMode = 1,
        @Seconds = 10;
    ```

3. As the stored procedure is run every 15 mins, it will log the data into
   tables in the FirstResponderKit database and retain the data for 30 days.
