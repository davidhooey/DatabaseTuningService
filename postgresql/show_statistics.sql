select *
from pg_stats
where schemaname = 'public'
order by tablename, attname;
