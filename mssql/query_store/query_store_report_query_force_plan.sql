use DatabaseName;

exec sp_query_store_force_plan @query_id = query_id, @plan_id = plan_id;
