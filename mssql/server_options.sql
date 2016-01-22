exec sp_configure 'show advanced option', '1';
reconfigure;
exec sp_configure;
exec sp_configure 'show advanced option', '0';
reconfigure;
