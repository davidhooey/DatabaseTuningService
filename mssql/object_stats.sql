use ApplicationDatabase;

select
    object_name(object_id) object_name,
    name as statistics_name,
    stats_date(object_id, stats_id) as update_date,
    auto_created,
    user_created,
    no_recompute,
    has_filter,
    filter_definition
from
    sys.stats
order by
    object_name;
