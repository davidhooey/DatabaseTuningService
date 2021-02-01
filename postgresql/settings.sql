select
    name,
    setting,
    short_desc
from
    pg_settings
order by
    name;
