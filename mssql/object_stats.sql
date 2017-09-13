use ApplicationDatabase;

select
	object_schema_name(s.object_id) object_schema,
	object_name(s.object_id) object_name,
	s.name as statistics_name,
	stats_date(s.object_id, s.stats_id) as last_stats_update,
	s.auto_created,
	s.user_created,
	s.no_recompute,
	s.has_filter,
	s.filter_definition
from
	sys.stats as s
	inner join
	sys.stats_columns as sc
		on s.object_id = sc.object_id
		and
		s.stats_id = sc.stats_id
	inner join
	sys.tables t
		on t.object_id = s.object_id
	inner join
	sys.schemas sch
		on sch.schema_id =  t.schema_id
where
	sch.name <> 'sys'
order by
	object_name;
