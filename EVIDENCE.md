---
lab7_ai_draft:
  source: ai
  tool: "Codex, GPT 6 Luna-High (as identified by the student), fresh Codex chat, 2026-12-12"
  verdict: confirmed
  slice: practice
  slice_sha256: fd55ad9aaebfb382484d237f4bd49165ab0fcc35b466052f3db4cd7bb586c901
  scylla_yaml_sha256: 5806b13274cf2500f400e389d3280996e4797d7a83131a08925d5a6522f92766
  buckets:
    events_by_repo: 4
    events_by_actor: 32
  reason: "Both GH tables loaded completely; all three nodes reported zero large-data records after flushing gh."
lab7_stress:
  image: scylladb/cassandra-stress:3.21.1
  command: 'write n=60000 cl=QUORUM -schema "replication(strategy=NetworkTopologyStrategy,replication_factor=3)" -rate threads=32 fixed=2000/s -node 172.28.70.11 -mode native cql3'
  op_rate: 1965
  p99_ms: 0.7
  p999_ms: 1.5
  max_ms: 6.2
---
<!-- ai-generated: 100% - Codex assembled actual local transcripts and wrote the reasoning from DATA-SPEC.md; student review required. -->

# Lab 7 evidence

## AI draft

The first answer from the separate chat is saved unchanged in `db/ai-model-proposal.cql`.
Its SHA-256 at judging time was `1781b40a113410de22baf32a6ccf7ecf0ca37866696b2e9d4d6153234e327a01`.
It uses NetworkTopologyStrategy, datacenter1 RF 3, and default tablets. Repository and actor partitions are
respectively `(repo, day, bucket)` with B=4 and `(actor, day, bucket)` with B=32; both cluster by
`(created_at, event_id)`. Tickets are keyed by ticket_id and cluster by `(at, phase)`, so simultaneous
creation and acknowledgement remain separate rows. No surrounding prose was supplied with the CQL.

Every statement was accepted. In the definitive judging run the gh keyspace was dropped, the original draft
applied again, and both GH tables completely loaded before the final flush. Each received 66,249 practice
events. The ticket table was skipped by the draft replay because the GH Archive slice contains no ticket
events; this does not assert that a real ticket stream was tested in the draft replay.
The database's verdict is **confirmed**, not inferred from whether the schema looks reasonable:

```text
$ .\itsmlab.ps1 load 7 --keyspace-from db/ai-model-proposal.cql
itsmlab: loading the tables of ai-model-proposal.cql at 172.28.70.11:9042, 172.28.70.12:9042, 172.28.70.13:9042 with the practice slice (66249 events); B for a bucket column from comments
gh.events_by_repo: 66249 rows in 10.5 s (repo, day, bucket, created_at, event_id, actor, hour, minute, org, type; bucket = event_id mod 4)
gh.events_by_actor: 66249 rows in 10.4 s (actor, day, bucket, created_at, event_id, hour, minute, org, repo, type; bucket = event_id mod 32)
gh.events_by_ticket: skipped: gh.events_by_ticket: its key (ticket_id, at, phase) is made of ticket columns; the slice has no tickets (D-16)
next: `itsmlab guardrails 7 --keyspace <keyspace>` flushes every node and shows what the database recorded
```

```text
$ .\itsmlab.ps1 guardrails 7 --keyspace gh
guardrails 7: 3 nodes flushed (gh) and read in 4 s
n1 (172.28.70.11): 0 record(s)
n2 (172.28.70.12): 0 record(s)
n3 (172.28.70.13): 0 record(s)
convicted:     none
not convicted: gh.events_by_actor, gh.events_by_repo, gh.events_by_ticket
```

The zero records on n1, n2 and n3 mean that no draft table or dependent view was convicted. That verdict is
about this practice slice. D-05 permits more events than this practice window: 12,000 per actor and 1,500
per repository. The chosen bucket counts still leave an expected 375 rows per partition at those bounds;
the arithmetic below explains the margin and its distribution assumption rather than claiming that a
practice pass proves every possible input safe. I retained the draft's keys, bucket counts, RF and unique
event identifiers in the final model. I removed the unused GH hour/minute columns and ticket day column:
none of our queries needs them. The original draft itself remains unedited. The draft keyspace was dropped
before applying the final schema, so IF NOT EXISTS could not silently retain the draft tables.

## Guardrails

The instructor schema was applied and loaded with the practice slice. This is the actual first query,
before our explicit flush; automatic flushing had already written part of the partition:

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"
keyspace_name | table_name      | partition_key       | rows | partition_size
---------------+-----------------+---------------------+------+----------------
    instructor | events_by_actor | github-actions[bot] | 6206 |         411183

(1 rows)
```

After `nodetool flush instructor` on n1, n2 and n3, the same query showed two SSTable records:

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"
keyspace_name | table_name      | partition_key       | rows | partition_size
---------------+-----------------+---------------------+------+----------------
    instructor | events_by_actor | github-actions[bot] | 6206 |         411183
    instructor | events_by_actor | github-actions[bot] | 4586 |         298853

(2 rows)
```

The 6,206 and 4,586 rows are fragments of the same bot partition, not two actors. I then ran
`docker compose -f ring/compose.yml exec -T n1 nodetool compact instructor` and the same command on n2 and n3.
After compaction the query reports the complete partition:

```text
$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "SELECT keyspace_name, table_name, partition_key, rows, partition_size FROM system.large_partitions WHERE keyspace_name = 'instructor' AND table_name = 'events_by_actor';"
keyspace_name | table_name      | partition_key       | rows  | partition_size
---------------+-----------------+---------------------+-------+----------------
    instructor | events_by_actor | github-actions[bot] | 10792 |         713967

(1 rows)
```

10,792 counts that actor's events in the practice slice, rather than all 66,249 events or the number of
replicas. Each node holds a replica at RF 3 and records its own SSTables; the large-data tables are local
to the queried node. These records arise when SSTables are written at an automatic/explicit flush or
compaction. An empty table before a flush would only mean no qualifying SSTable had yet been written;
our first query was already nonempty, so claiming it returned zero would misdescribe this experiment.
The warnings record oversized data without rejecting writes. Our final model, loaded afresh and explicitly
flushed on every node, produced no such warning:

```text
$ .\itsmlab.ps1 guardrails 7
itsmlab: keyspace gh (db/model.yaml; --keyspace for another)
guardrails 7: 3 nodes flushed (gh) and read in 4 s
n1 (172.28.70.11): 0 record(s)
n2 (172.28.70.12): 0 record(s)
n3 (172.28.70.13): 0 record(s)
convicted:     none
not convicted: gh.events_by_actor, gh.events_by_repo, gh.events_by_ticket
```

## Model

The questions determine these queries, written into db/model.yaml before db/schema.cql:

```sql
SELECT event_id FROM gh.events_by_repo
WHERE repo = :repo AND day = :day AND bucket IN :buckets
  AND created_at >= :from_ts AND created_at < :to_ts;
SELECT event_id FROM gh.events_by_actor
WHERE actor = :actor AND day = :day AND bucket IN :buckets
  AND created_at >= :from_ts AND created_at < :to_ts;
SELECT at, phase FROM gh.events_by_ticket WHERE ticket_id = :ticket_id;
```

Every query names the whole partition key; IN enumerates all buckets. Within each partition the first
clustering column created_at supports the half-open time range directly, without ALLOW FILTERING or TOKEN.
`event_id bigint` follows created_at in the key: distinct events in the same second cannot overwrite one
another. The ticket key includes at and phase, preserving creation and acknowledgement at the same instant.
The window is at most 15 minutes within one UTC day. The day field limits accumulated growth across days;
it does not divide the events inside a single slice.

| Table | Partition key | Clustering columns | B | At D-05's bound | Margin to 1,000 |
|---|---|---|---|---|---|
| events_by_repo | repo, day, bucket | created_at, event_id | 4 | 1,500/4 = 375 expected | 625 below threshold at the mean |
| events_by_actor | actor, day, bucket | created_at, event_id | 32 | 12,000/32 = 375 expected | 625 below threshold at the mean |
| events_by_ticket | ticket_id | at, phase | none | at most four lifecycle events | at least 996 rows of margin |

Buckets use event_id modulo B. Under the approximately uniform remainders observed in GH Archive, the
per-bucket binomial standard deviation is sqrt(n*(1/B)*(1-1/B)): 16.77 for repositories and 19.06 for actors.
Mean plus six standard deviations is about 476 and 490 respectively, still well below 1,000. This is a
distribution-based safety margin, not a deterministic guarantee for adversarial event ids all sharing one
remainder. It is designed for the published historical-slice workload. B=12 for actors would put the mean
at the threshold and leave no margin; a day-only partition would leave up to 12,000 rows together.
The practice slice actually gives a largest repository bucket of 140 and actor bucket of 367, computed from
the canonical events with these exact modulo rules. Every node's flushed large-data tables are also empty
for our model, checking the byte/row/cell thresholds in addition to this row arithmetic.

The cost is fan-out: each repository query touches four partitions and each actor query 32, including empty
ones, rather than one. The service pays that read cost to avoid a hot actor partition. Ticket ids already
bound a partition to four phases, so adding a bucket there would add complexity without a useful bound.
The live svcdesk stream loaded eight events from five tickets, including simultaneous creation/acknowledgement.
The final checker will create its own tickets and compare every returned (at, phase), not trust this prose.

## CAP

The commands and actual output below stop two nodes, read our actor query, attempt one schema change with a
90-second client timeout, and restore the ring. The CREATE TABLE was issued once; it was not retried.

```text
$ docker compose -f ring/compose.yml stop n2 n3
 Container itsm-lab7-n3-1 Stopping 
 Container itsm-lab7-n2-1 Stopping 
 Container itsm-lab7-n2-1 Stopped 
 Container itsm-lab7-n3-1 Stopped 

$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack 
UN 172.28.70.11 21.90 MiB 256    ?    1444e7fa-8542-4b79-96b2-167f2cae326e rack1
DN 172.28.70.12 21.82 MiB 256    ?    84e023d4-b5bc-4edb-8886-9262e6d12630 rack1
DN 172.28.70.13 21.86 MiB 256    ?    8b496737-fd72-4491-bacc-436ecec5aa7e rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "CONSISTENCY ONE; SELECT event_id FROM gh.events_by_actor WHERE actor = 'github-actions[bot]' AND day = '2025-01-15' AND bucket IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31) AND created_at >= '2025-01-15 15:00:00+0000' AND created_at < '2025-01-15 15:00:02+0000';"
Consistency level set to ONE.

 event_id
-------------
 45588038818
 45588039013
 45588038824
 45588038153
 45588039114
 45588038155
 45588038539
 45588038220
 45588038284
 45588038670
 45588038096
 45588038448
 45588038097
 45588038325
 45588038902
 45588038776
 45588038808
 45588039128
 45588039065
 45588038682
 45588038655

(21 rows)

$ docker compose -f ring/compose.yml exec -T n1 cqlsh -e "CONSISTENCY QUORUM; SELECT event_id FROM gh.events_by_actor WHERE actor = 'github-actions[bot]' AND day = '2025-01-15' AND bucket IN (0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31) AND created_at >= '2025-01-15 15:00:00+0000' AND created_at < '2025-01-15 15:00:02+0000';"
<stdin>:1:NoHostAvailable: ('Unable to complete the operation against any hosts', {<Host: 172.28.70.11:9042 datacenter1>: Unavailable('Error from server: code=1000 [Unavailable exception] message="Cannot achieve consistency level for cl QUORUM. Requires 2, alive 1" info={\'consistency\': \'QUORUM\', \'required_replicas\': 2, \'alive_replicas\': 1}')})
Consistency level set to QUORUM.

$ docker compose -f ring/compose.yml exec -T n1 cqlsh --request-timeout=90 -e "CREATE TABLE gh.cap_probe (pk int PRIMARY KEY);"
<stdin>:1:NoHostAvailable: ('Unable to complete the operation against any hosts', {<Host: 172.28.70.11:9042 datacenter1>: <Error from server: code=0000 [Server error] message="group [b7d6db51-f61a-11f1-949d-e8c2f63ee781] raft operation [read_barrier] timed out, there is no raft quorum, total voters count 3, alive voters count 1, dead voters [84e023d4-b5bc-4edb-8886-9262e6d12630,8b496737-fd72-4491-bacc-436ecec5aa7e]">})

$ docker compose -f ring/compose.yml start n2 n3
 Container itsm-lab7-n1-1 Waiting 
 Container itsm-lab7-n1-1 Waiting 
 Container itsm-lab7-n1-1 Healthy 
 Container itsm-lab7-n1-1 Healthy 
 Container itsm-lab7-n2-1 Starting 
 Container itsm-lab7-n3-1 Starting 
 Container itsm-lab7-n2-1 Started 
 Container itsm-lab7-n3-1 Started 

$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack 
UN 172.28.70.11 29.71 MiB 256    ?    1444e7fa-8542-4b79-96b2-167f2cae326e rack1
DN 172.28.70.12 21.82 MiB 256    ?    84e023d4-b5bc-4edb-8886-9262e6d12630 rack1
DN 172.28.70.13 21.86 MiB 256    ?    8b496737-fd72-4491-bacc-436ecec5aa7e rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless

$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack 
UN 172.28.70.11 29.71 MiB 256    ?    1444e7fa-8542-4b79-96b2-167f2cae326e rack1
DN 172.28.70.12 21.82 MiB 256    ?    84e023d4-b5bc-4edb-8886-9262e6d12630 rack1
DN 172.28.70.13 21.86 MiB 256    ?    8b496737-fd72-4491-bacc-436ecec5aa7e rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless

$ docker compose -f ring/compose.yml exec -T n1 nodetool status
Datacenter: datacenter1
=======================
Status=Up/Down/eXcluded
|/ State=Normal/Leaving/Joining/Moving
-- Address      Load      Tokens Owns Host ID                              Rack 
UN 172.28.70.11 29.71 MiB 256    ?    1444e7fa-8542-4b79-96b2-167f2cae326e rack1
UN 172.28.70.12 21.82 MiB 256    ?    84e023d4-b5bc-4edb-8886-9262e6d12630 rack1
UN 172.28.70.13 21.86 MiB 256    ?    8b496737-fd72-4491-bacc-436ecec5aa7e rack1

Note: Non-system keyspaces don't have the same replication settings, effective ownership information is meaningless
```

ONE needed one replica and the surviving n1 had the data, so it returned 21 rows. QUORUM needs floor(3/2)+1=2
replicas; only one was alive, so the coordinator refused the same read immediately with Requires 2, alive 1.
This refusal concerns the data plane. CREATE TABLE instead needs the Raft group-0 majority for a schema
operation in the control plane. It waited for that majority to become available, then the server reported
there is no raft quorum. The 90-second client timeout allowed the roughly 60-second server timeout to answer;
a default ten-second OperationTimedOut would only demonstrate a client giving up. Starting n2/n3 again
restored three UN nodes on the same fixed IP addresses, which is essential to preserving their identities.

## Stress

This was a separate final benchmark with all three nodes up and no concurrent loader or CAP experiment.
The Results summary is copied from that run, not the earlier exploratory benchmark.

```text
$ docker run --rm --network itsm-lab7_ring scylladb/cassandra-stress:3.21.1 write n=60000 cl=QUORUM -schema "replication(strategy=NetworkTopologyStrategy,replication_factor=3)" -rate threads=32 fixed=2000/s -node 172.28.70.11 -mode native cql3

Results:
Op rate                   :    1,965 op/s  [WRITE: 1,965 op/s]
Partition rate            :    1,965 pk/s  [WRITE: 1,965 pk/s]
Row rate                  :    1,965 row/s [WRITE: 1,965 row/s]
Latency mean              :    0.3 ms [WRITE: 0.3 ms]
Latency median            :    0.3 ms [WRITE: 0.3 ms]
Latency 95th percentile   :    0.5 ms [WRITE: 0.5 ms]
Latency 99th percentile   :    0.7 ms [WRITE: 0.7 ms]
Latency 99.9th percentile :    1.5 ms [WRITE: 1.5 ms]
Latency max               :    6.2 ms [WRITE: 6.2 ms]
```

60,000 writes at fixed=2000/s require at least 30 seconds; the tool reports 30 seconds of operation time and
1,965 writes/s, only (2000-1965)/2000=1.75% below the target, inside the permitted 10% band. There were zero
reported errors. RF 3 with cl=QUORUM requires acknowledgement from two replicas for each write, unlike a
default RF 1 / LOCAL_ONE run. The warm-up was the tool's 15,000 writes and is separate from the measured 60,000.

p99 was 0.7 ms, p99.9 was 1.5 ms, and the maximum was 6.2 ms: the maximum is about 8.86 times p99.
Approximately 600 writes lie in the slowest 1% and 60 in the slowest 0.1%; the maximum describes one extreme
write, not the typical tail. Those operations include replica/network waits and whatever CPU scheduling or
storage stalls occurred in this shared Docker VM. We did not record per-request traces or scheduler profiles,
so these aggregate numbers cannot identify which wait caused the single slowest write. They do show why a
good p99 does not promise a similarly small maximum. Fixed rate measures from when each write should have
started; measuring only from when a delayed write actually starts would hide queued delay during a stall
(coordinated omission). These laptop measurements are evidence for this workload, not production capacity.
