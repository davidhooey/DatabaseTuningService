server_options.sql
==================

List all server options.


### Column Details

Column        | Description
------------- | -------------------------------------------------------
name          | Name of the configuration option.
minimum       | Minimum value of the configuration option.
maximum       | Maximum value of the configuration option.
config_value  | Value to which the configuration option was set using sp_configure.
run_value     | Currently running value of the configuration option.


### Required Permission

ALTER SETTINGS
