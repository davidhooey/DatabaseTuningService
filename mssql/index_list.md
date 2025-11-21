index_list.sql
==============

Generate a list of indexes within a database.

### Columns

Column                           | Description
-------------------------------- | ----------------------------------------------
table_name                       | Table name with the index.
index_name                       | Index name.
index_colums                     | Columns in the order defined within the index.
included_colums                  | Columns included in the index.
index_type                       | Index type.
is_primary_key                   | Generated from a PRIMARY KEY (1=primary key).
is_unique                        | Index is unique (0=non unique, 1=unique).
create_index_ddl                 | Index create statement.

### Required Permission

Query as database owner.
