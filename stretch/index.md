<!-- ai-generated: 100% - Codex captured the real index/view experiment and explained its schema. -->
# A secondary index is a materialized view

The experiment creates `gh_vnodes` with RF 3 and tablets disabled, then copies the final
`events_by_actor` columns, types, partition key and clustering key exactly. Only its keyspace changes.
This separate copy leaves the Core tables and their default tablets alone. The ring has one rack;
a tablets RF-3 keyspace on this ring refuses secondary indexes because it is not RF-rack-valid.

Before applying `stretch/index.cql`, system_schema.views had no rows. The CQL file was supplied to
cqlsh on standard input. Afterwards the index's view appears, followed by its actual columns:

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, view_name, base_table_name FROM system_schema.views;"

 keyspace_name | view_name | base_table_name
---------------+-----------+-----------------


(0 rows)

$ docker compose -f ring/compose.yml exec -T n1 cqlsh

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, view_name, base_table_name FROM system_schema.views;"

 keyspace_name | view_name                   | base_table_name
---------------+-----------------------------+-----------------
     gh_vnodes | actor_events_repo_idx_index | events_by_actor

(1 rows)

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT column_name, kind, position, type FROM system_schema.columns WHERE keyspace_name = 'gh_vnodes' AND table_name = 'actor_events_repo_idx_index';"

 column_name | kind          | position | type
-------------+---------------+----------+-----------
       actor |    clustering |        1 |      text
      bucket |    clustering |        3 |       int
  created_at |    clustering |        4 | timestamp
         day |    clustering |        2 |      date
    event_id |    clustering |        5 |    bigint
   idx_token |    clustering |        0 |    bigint
        repo | partition_key |        0 |      text

(7 rows)
```

`actor_events_repo_idx_index` is the secondary index's view of `events_by_actor`. Its partition key is
`repo`, while idx_token and the base table's key columns form the clustering key. Consequently this
index groups all rows of one repository together, even though the base table distributes them across
actors, days and 32 buckets. It is an additional physical access path with storage and write costs,
not an instruction to scan the base table more cleverly. It could recreate an oversized partition:
D-05 permits 1,500 events per repository, above the 1,000-row threshold. We deliberately keep this
demonstration in a separate, unloaded copy, and add no such index to the Core model. Discovering
the view is direct database evidence of that consequence; we do not claim to have loaded or measured
an oversized view in this experiment.
