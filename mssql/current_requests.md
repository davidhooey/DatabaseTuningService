current_requests.sql
====================

View requests (queries) currently executing.

### Columns

Column                           | Description
-------------------------------- | --------------------------------------------
program_name                     | Client program that initiated the request.
login_name                       | SQL Server login used for this execution.
host_name                        | Name of the client workstation.
client_net_address               | IP address of the client workstation.
session_id                       | ID of the session which this request is related.
database_id                      | ID of the database the request is executing against.
request_id                       | Unique request ID.
transaction_id                   | ID of the transaction in which this request executes.
status                           | Request status, Background, Running, Runnable, Sleeping, Suspended.
sql_handle                       | SQL handle for this request's SQL.
plan_handle                      | Plan handle for this requests's SQL execution plan.
blocking_session_id              | ID of the session that is blocking this request.
wait_type                        | Type of wait if this request is blocked.
wait_time                        | Wait time in ms if this request is blocked.
last_wait_type                   | Type of wait if this request has previously been blocked.
wait_resource                    | Resource the request is waiting for if blocked.
open_transaction_count           | Number of transaction open for this request.
open_resultset_count             | Number of result sets open for this request.
cpu_time                         | CPU time used by this request.
total_elapsed_time               | Total elapsed time in ms since the request arrived.
reads                            | Number of disk reads performed by this request.
writes                           | Number of disk writes performed by this request.
logical_reads                    | Number of logical reads performed by this request.
transaction_isolation_level      | Isolation level of the transaction for this request.
transaction_isolation_level_text | Isolation level of the transaction for this request in text form.
row_count                        | Number of rows returned to the client for this request.
objectid                         | ID of the object.
text                             | Text of the SQL query.
query_plan                       | Query plan in XML format.


### Required Permission

VIEW SERVER STATE
