<!-- ai-generated: 100% - Codex documented the real Alternator API experiment. -->
# Ticket notes through Alternator

Run the course ring with `compose.override.yml` as the second Compose file. It enables
port 8000 and `alternator-write-isolation always` on every node while leaving the Core
ring file unchanged. These local experiment endpoints require no AWS credentials.

`requests.jsonl` records seven actual curl calls in execution order; `responses.jsonl`
contains their parsed JSON response bodies, one per line. The calls create a ticket-note
table, write two numbered notes, read the recovery note, attempt a conditional duplicate,
query the ticket's notes, and delete the table. The failed conditional write returns
ConditionalCheckFailedException. The subsequent consistent Query returns the original
recovery note, demonstrating that the duplicate did not overwrite it. Both reads use
ConsistentRead. The last DeleteTable makes the sequence replayable on a fresh state.

Example replay from bash with curl and jq, after enabling the override:

```sh
bash stretch/alternator/send.sh < stretch/alternator/requests.jsonl
```

Each line sends its `body` as JSON with `X-Amz-Target` set to its `target`. Compare the
parsed answers rather than whitespace or field order. The checker ignores the published
per-run metadata fields, including TableId, CreationDateTime and WarmThroughput; the
ticket notes, query order and conditional refusal remain reproducible.
