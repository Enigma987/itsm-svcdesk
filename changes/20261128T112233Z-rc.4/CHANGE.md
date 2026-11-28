---
lab6_change:
  id: CHG-20261128T112233Z
  candidate: "itsmlab.local/lab6-candidate:313421d1d326"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: canary
  change_type: standard
  risk: low
  rollback_plan: "Atomically restore Caddy weights 100/0/0, and switch svcdesk-2-1 off in flag mode; keep the stable container serving throughout."
  started: 2026-11-28T11:22:33Z
  finished: 2026-11-28T11:24:10Z
  outcome: promoted
  reason: "shadow and every canary step passed the configured SLI and completion-throughput gates"
  actions:
    - {at: 2026-11-28T11:22:34Z, action: "read release plan and accepted Lab 3 SLO thresholds from configuration", autonomy: read-only}
    - {at: 2026-11-28T11:22:34Z, action: "isolate candidate at routing weights 100/0/0", autonomy: closed-loop}
    - {at: 2026-11-28T11:22:34Z, action: "set svcdesk-2-1 enabled percentage to 100", autonomy: closed-loop}
    - {at: 2026-11-28T11:22:35Z, action: "confirmed flag state true through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:22:36Z, action: "start isolated candidate through Compose with no dependency recreation", autonomy: closed-loop}
    - {at: 2026-11-28T11:22:36Z, action: "mirror live searches to candidate while serving users from stable", autonomy: closed-loop}
    - {at: 2026-11-28T11:22:36Z, action: "shadow confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:22:39Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:42Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:45Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:45Z, action: "shadow established fresh scrape baseline at counter 174", autonomy: read-only}
    - {at: 2026-11-28T11:22:48Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:51Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:54Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:22:57Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:00Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:03Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:03Z, action: "finish shadow and restore direct stable routing", autonomy: closed-loop}
    - {at: 2026-11-28T11:23:03Z, action: "set candidate routing weight to 10 percent", autonomy: closed-loop}
    - {at: 2026-11-28T11:23:03Z, action: "canary-10 confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:23:06Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:09Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:09Z, action: "canary-10 established fresh scrape baseline at counter 1098", autonomy: read-only}
    - {at: 2026-11-28T11:23:12Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:15Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:18Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:21Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:24Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:27Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:31Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:34Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:37Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:40Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:43Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:46Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:49Z, action: "canary-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:49Z, action: "set candidate routing weight to 50 percent", autonomy: closed-loop}
    - {at: 2026-11-28T11:23:49Z, action: "canary-50 confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:23:52Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:55Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:23:55Z, action: "canary-50 established fresh scrape baseline at counter 1278", autonomy: read-only}
    - {at: 2026-11-28T11:23:58Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:24:01Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:24:04Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:24:07Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:24:10Z, action: "canary-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:24:10Z, action: "promote candidate at routing weights 0/100/0", autonomy: closed-loop}
---
# Change record

## Why this change type

This is a standard change under the laboratory's pre-authorised release procedure. The candidate is isolated
behind a shadow test before it receives user traffic, then follows a documented percentage plan. The stable
container stays available for an atomic routing rollback. This classification depends on the recorded practice
results and a fixed, tested procedure. Changing the SLO, routing topology or gate would require assessment and
authorisation as a normal change before running it again. No emergency override is part of this procedure.

## Risk and what bounds it

Errors, slow answers and missing completions are separate failure signals. The gate samples both SLI counters
at one evaluation time and rejects stalled completion throughput. Shadow responses are discarded, while users
receive the stable build. After shadow validation the release remains at 10 percent for 45 seconds before
50 percent for 20 seconds. A failed gate or its deadline restores stable routing and records the observed reason.
The declared risk is low within this course's fault model and measured traffic rate. Common dependency failures,
control-plane failures and regressions outside the measured search route remain operational risks.

## The actions and their autonomy

Prometheus and flag-state observations are read-only actions. Starting the isolated candidate, changing routing
or flag percentages, promoting and rolling back are closed-loop actions under the pre-authorised procedure.
The actions in the front matter record their actual order and UTC instants. There is no interactive approval
during a run with closed stdin.
