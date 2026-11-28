---
lab6_change:
  id: CHG-20261128T112617Z
  candidate: "itsmlab.local/lab6-candidate:313421d1d326"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: flag
  change_type: standard
  risk: low
  rollback_plan: "Atomically restore Caddy weights 100/0/0, and switch svcdesk-2-1 off in flag mode; keep the stable container serving throughout."
  started: 2026-11-28T11:26:17Z
  finished: 2026-11-28T11:27:58Z
  outcome: promoted
  reason: "shadow and every flag step passed the configured SLI and completion-throughput gates"
  actions:
    - {at: 2026-11-28T11:26:17Z, action: "read release plan and accepted Lab 3 SLO thresholds from configuration", autonomy: read-only}
    - {at: 2026-11-28T11:26:17Z, action: "isolate candidate at routing weights 100/0/0", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:17Z, action: "set svcdesk-2-1 enabled percentage to 100", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:18Z, action: "confirmed flag state true through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:26:19Z, action: "start isolated candidate through Compose with no dependency recreation", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:19Z, action: "mirror live searches to candidate while serving users from stable", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:19Z, action: "shadow confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:26:23Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:23Z, action: "shadow established fresh scrape baseline at counter 18", autonomy: read-only}
    - {at: 2026-11-28T11:26:26Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:29Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:32Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:35Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:38Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:41Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:44Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:44Z, action: "finish shadow and restore direct stable routing", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:44Z, action: "set svcdesk-2-1 enabled percentage to 0", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:45Z, action: "confirmed flag state false through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:26:45Z, action: "route users to candidate with feature disabled", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:45Z, action: "set svcdesk-2-1 enabled percentage to 10", autonomy: closed-loop}
    - {at: 2026-11-28T11:26:46Z, action: "flag-10 confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:26:49Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:52Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:55Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:26:55Z, action: "flag-10 established fresh scrape baseline at counter 997", autonomy: read-only}
    - {at: 2026-11-28T11:26:58Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:01Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:04Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:07Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:10Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:13Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:17Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:20Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:23Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:26Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:29Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:32Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:35Z, action: "flag-10 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:35Z, action: "set svcdesk-2-1 enabled percentage to 50", autonomy: closed-loop}
    - {at: 2026-11-28T11:27:36Z, action: "flag-50 confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:27:39Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:42Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:45Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:45Z, action: "flag-50 established fresh scrape baseline at counter 1267", autonomy: read-only}
    - {at: 2026-11-28T11:27:48Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:51Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:54Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:57Z, action: "flag-50 read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:27:57Z, action: "set svcdesk-2-1 enabled percentage to 100", autonomy: closed-loop}
    - {at: 2026-11-28T11:27:58Z, action: "confirmed flag state true through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:27:58Z, action: "promote candidate with feature enabled for all searches", autonomy: closed-loop}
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
