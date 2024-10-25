use DatabaseName;

select
	qt.query_text_id,
	qt.query_sql_text,
	qt.statement_sql_handle
from
	sys.query_store_query_text qt
where
	qt.query_sql_text like '%query_text_search_string%';
