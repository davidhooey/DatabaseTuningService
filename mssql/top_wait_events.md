top_wait_events.sql
===================

Whenever SQL Server is waiting on a resource, it records the time spend
waiting. Time is accumulated since restart or last time the stats where
cleared.

To clear the stats, either restart the instance or execute the following.

dbcc sqlperf('sys.dm_os_wait_stats', CLEAR);


### Column Details

Column        | Description
------------- | ---------------------------------------------------------------
wait_type     | The name of the wait event.
wait_time_sec | Seconds waiting for the event.
percentage    | Percentage of all waits.


### Required Permission

VIEW SERVER STATE
