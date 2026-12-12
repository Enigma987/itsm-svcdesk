<!-- ai-generated: 100% - Claude Code (Opus 5.5) wrote this file from the course's Lab 7 design; the lecturer reviews it -->
# Lab 7 - what is in this folder

| file | what it is |
|---|---|
| [HANDOUT.md](HANDOUT.md) | start here: before the lab, the minute budget, the ring and the eight steps with their commands, the traps, specs, the grader's protocol, AI usage, the licence and the data, deliverables, submission |
| [DATA-SPEC.md](DATA-SPEC.md) | the whole rulebook, D-01 to D-24: the ring, the course's `scylla.yaml` and its thresholds, the slices and the loader's vocabulary, the model and its query markers, the conviction and how to read `system.large_*`, the AI draft and its replay, `EVIDENCE.md` and the CAP strings, the Stretch options, a worked example of the bucket arithmetic, every number and SHA-256 |
| [CHECKS.md](CHECKS.md) | every published Tier A check, generated from the checker itself |
| [ring/compose.yml](ring/compose.yml) | the ring: three nodes of `scylladb/scylla:2026.4.1` pinned by digest, the lab's flags, fixed addresses on 172.28.70.0/24, seeds by address, CQL of `n1` on localhost:9042, the course's `scylla.yaml` mounted read-only |
| [scylla/scylla.yaml](scylla/scylla.yaml) | the course's `scylla.yaml`, byte for byte: the image's own with the five large-data thresholds lowered (SHA-256 `5806b132...`, DATA-SPEC.md section 9) |
| [db/instructor-hot-partition.cql](db/instructor-hot-partition.cql) | the course's hot-partition schema, one partition per repository and one per actor: convicted on every slice (D-14), and the no-AI path's draft (D-15) |
| [db/model.example.yaml](db/model.example.yaml) | the shape of `db/model.yaml`: the keyspace, the buckets, the three queries with their markers |
| [ai/PROMPT.md](ai/PROMPT.md) | the prompt for the AI draft, the same for everyone, and how to save the answer |
| [EVIDENCE-template.md](EVIDENCE-template.md) | the shape of `EVIDENCE.md`: the front matter `lab7_ai_draft` and `lab7_stress`, and the five sections with their prompts |
| [stretch/](stretch/README.md) | the four Stretch options: vector search (1), Alternator over `curl` (2), an index that is a view (3), shard per core (4) |
| [.gitignore](.gitignore) | `data/`: the practice slice stays out of every repository |

## What goes where

| from this folder | where it goes |
|---|---|
| `ring/compose.yml` | `ring/compose.yml`, unchanged (or with another subnet, if yours collides) |
| `scylla/scylla.yaml` | `scylla/scylla.yaml`, byte for byte: check its SHA-256 after copying (HANDOUT.md, "Before you start") |
| `db/instructor-hot-partition.cql` | `db/instructor-hot-partition.cql` (and, on the no-AI path, copied as `db/ai-model-proposal.cql`) |
| `db/model.example.yaml` | `db/model.yaml`, yours |
| `EVIDENCE-template.md` | `EVIDENCE.md` |
| `ai/PROMPT.md` | nowhere: you give it to an assistant, and its answer becomes `db/ai-model-proposal.cql` |
| `stretch/...` | as `stretch/README.md` says, for the options you choose |

`db/schema.cql` is yours from the first line: no template ships for it. Nothing here is a solution. The ring and
`scylla.yaml` are the course's and meant to stay as they are; the example model shows the shape of `db/model.yaml`
and the markers its queries may use, and its keys and buckets are yours to derive and defend; the evidence template
shows shapes and placeholders (`TODO`, `??`), and an unedited template fails its checks. The instructor schema is
wrong on purpose.

`data/practice.jsonl.gz` is not in this folder and never in your repository: `./itsmlab.sh slice 7` downloads GH
Archive's hour and trims it on your machine (HANDOUT.md, "Where the data comes from").

Everything about the checker, receipts, attempts and deadlines is in the course [README](../README.md).
