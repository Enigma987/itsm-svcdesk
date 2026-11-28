---
lab6_change:
  id: CHG-20261128T112504Z
  candidate: "itsmlab.local/lab6-candidate:e73405de7098"
  stable: "ghcr.io/swasik/svcdesk-v2-seeded:2.0.0"
  strategy: flag
  change_type: standard
  risk: low
  rollback_plan: "Atomically restore Caddy weights 100/0/0, and switch svcdesk-2-1 off in flag mode; keep the stable container serving throughout."
  started: 2026-11-28T11:25:04Z
  finished: 2026-11-28T11:25:23Z
  outcome: rolled-back
  reason: "shadow: availability bad share 0.4165724347 exceeds 0.05 with 213.70470000000003 failures"
  actions:
    - {at: 2026-11-28T11:25:05Z, action: "read release plan and accepted Lab 3 SLO thresholds from configuration", autonomy: read-only}
    - {at: 2026-11-28T11:25:05Z, action: "isolate candidate at routing weights 100/0/0", autonomy: closed-loop}
    - {at: 2026-11-28T11:25:05Z, action: "set svcdesk-2-1 enabled percentage to 100", autonomy: closed-loop}
    - {at: 2026-11-28T11:25:06Z, action: "confirmed flag state true through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:25:07Z, action: "start isolated candidate through Compose with no dependency recreation", autonomy: closed-loop}
    - {at: 2026-11-28T11:25:07Z, action: "mirror live searches to candidate while serving users from stable", autonomy: closed-loop}
    - {at: 2026-11-28T11:25:07Z, action: "shadow confirmed Prometheus is available before collecting a fresh phase baseline", autonomy: read-only}
    - {at: 2026-11-28T11:25:10Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:25:13Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:25:13Z, action: "shadow established fresh scrape baseline at counter 85", autonomy: read-only}
    - {at: 2026-11-28T11:25:16Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:25:19Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:25:22Z, action: "shadow read completed searches, errors and latency buckets from Prometheus", autonomy: read-only}
    - {at: 2026-11-28T11:25:22Z, action: "set svcdesk-2-1 enabled percentage to 0", autonomy: closed-loop}
    - {at: 2026-11-28T11:25:23Z, action: "confirmed flag state false through OFREP", autonomy: read-only}
    - {at: 2026-11-28T11:25:23Z, action: "restore stable routing 100/0/0", autonomy: closed-loop}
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
