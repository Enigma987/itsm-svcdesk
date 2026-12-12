-- ai-generated: 100% - Codex copied the actor table's columns/key into a vnodes keyspace to inspect an index view.
CREATE KEYSPACE IF NOT EXISTS gh_vnodes
  WITH replication = {'class': 'NetworkTopologyStrategy', 'datacenter1': 3}
  AND tablets = {'enabled': false};

-- buckets: 32
CREATE TABLE IF NOT EXISTS gh_vnodes.events_by_actor (
  actor text,
  day date,
  bucket int,
  created_at timestamp,
  event_id bigint,
  type text,
  repo text,
  org text,
  PRIMARY KEY ((actor, day, bucket), created_at, event_id)
) WITH CLUSTERING ORDER BY (created_at ASC, event_id ASC);

-- A deliberately instructive index: grouping by repo can undo the base table's bucketing.
CREATE INDEX IF NOT EXISTS actor_events_repo_idx ON gh_vnodes.events_by_actor (repo);
