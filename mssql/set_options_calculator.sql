/* https://learn.microsoft.com/en-us/sql/relational-databases/system-dynamic-management-objects/sys-dm-exec-plan-attributes-transact-sql?view=sql-server-ver15#set-options */

declare @set_options_hex varbinary(8) = 0x000010FB;
declare @set_options_dec int = convert(int, convert(varbinary(8), @set_options_hex, 1));

select
    @set_options_hex as set_options_hex,
    @set_options_dec as set_options_dec,
    case when (@set_options_dec & 1)       = 1      then 'ON' else 'OFF' end as "ANSI_PADDING",
    case when (@set_options_dec & 4)       = 4      then 'ON' else 'OFF' end as "FORCEPLAN",
    case when (@set_options_dec & 8)       = 8      then 'ON' else 'OFF' end as "CONCAT_NULL_YIELDS_NULL",
    case when (@set_options_dec & 16)      = 16     then 'ON' else 'OFF' end as "ANSI_WARNINGS",
    case when (@set_options_dec & 32)      = 32     then 'ON' else 'OFF' end as "ANSI_NULLS",
    case when (@set_options_dec & 64)      = 64     then 'ON' else 'OFF' end as "QUOTED_IDENTIFIER",
    case when (@set_options_dec & 128)     = 128    then 'ON' else 'OFF' end as "ANSI_NULL_DFLT_ON",
    case when (@set_options_dec & 256)     = 256    then 'ON' else 'OFF' end as "ANSI_NULL_DFLT_OFF",
    case when (@set_options_dec & 4096)    = 4096   then 'ON' else 'OFF' end as "ARITHABORT",
    case when (@set_options_dec & 8192)    = 8192   then 'ON' else 'OFF' end as "NUMERIC_ROUNDABORT",
    case when (@set_options_dec & 16384)   = 16384  then 'ON' else 'OFF' end as "DATEFIRST",
    case when (@set_options_dec & 32768)   = 32768  then 'ON' else 'OFF' end as "DATEFORMAT",
    case when (@set_options_dec & 131072)  = 131072 then 'ON' else 'OFF' end as "UPON",
    case when (@set_options_dec & 262144)  = 262144 then 'ON' else 'OFF' end as "ROWCOUNT";
