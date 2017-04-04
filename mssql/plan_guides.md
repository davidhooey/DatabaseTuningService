Plan Guides
===========

Plan Guides can be used to force the usage of a particular query plan. A Plan
Guide can be created from a cached query plan. Creating a Plan Guide requires
a `name` and `plan_handle`.


### Creating Plan Guide

1. Determine `plan_handle` from the query cache matching the desired query
   plan. Use `cached_query_stats.sql` or `current_requests.sql` to determine
   the `plan_handle`. Also, the following script can be used to search for a
   cached query.
```sql
select
	deqs.plan_handle,
    dest.text
from
    sys.dm_exec_query_stats deqs
    cross apply
    sys.dm_exec_sql_text(deqs.plan_handle) as dest
where
    lower(dest.text) like '%query to search%';
```

2. Execute `sp_create_plan_guide_from_handle` specifying a Plan Guide name and
   passing in the `plan_handle` identified.
```sql
execute sp_create_plan_guide_from_handle
   @name =  N'Plan Guide Name Of Your Choice',
   @plan_handle = PLAN_HANDLE_HERE
   @statement_start_offset = null;
```

3. Verify the Plan Guide was created.
```sql
select * from sys.plan_guides;
```


### Creating Plan Guide Using Single Script

The following script can be used to create a Plan Guide by searching for a
cached query string. Change the `Plan Guide Name` to the desired name, change
`query to search` to the query string to be found.

```sql
use ApplicationDatabase;
go

begin transaction

declare @plan_handle varbinary(64);

select
	@plan_handle = deqs.plan_handle
from
    sys.dm_exec_query_stats deqs
    cross apply
    sys.dm_exec_sql_text(deqs.plan_handle) as dest
where
    lower(dest.text) like '%query to search%';

execute sp_create_plan_guide_from_handle
    @name =  N'Plan Guide Name',
    @plan_handle = @plan_handle,
    @statement_start_offset = null;

commit transaction
go

select * from sys.plan_guides;
go
```


### Verify Plan Guide Is Used

After the Plan Guide has been created, subsequent executions of the query
should use the query plan within the Plan Guide. Using `cached_query_stats.sql`
or `current_requests.sql` scripts, will show the query plan.

Verify using query plan XML:

- The XML of the query plan should contain the `PlanGuideDB="DatabaseName"` and
  `PlanGuideName="Plan Guide Name"` attributes. These attributes indicate the
  Plan Guide is being used.

Verify using the query plan diagram:

- Right-click on the first node in the diagram and select Properties. The
  properties should show the `PlanGuideDB` and `PlanGuideName` properties.


### Deleting Plan Guide

To delete a Plan Guide, supply the Plan Guide name to the following procedure.

```sql
execute sp_control_plan_guide N'DROP', N'Plan Guide Name To Delete';
```
