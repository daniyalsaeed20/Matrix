# Tokio — security

On-demand pack reference (PKG-TK). Not always-on.

## Must

- Treat cancel and timeout as security-relevant for resource exhaustion: unbounded tasks/channels can DoS the process
- Do not trust peer-supplied concurrency hints (batch sizes, fan-out counts) without caps
- Retries must not amplify load against shared backends without backoff and caps
- When composed with Tauri/IPC: validate payloads before spawning work; cancel orphaned tasks when the request ends

## Edge

- Semantic memory-safety / exploit absence remains human REVIEW — Guard must not claim omniscience (GRD-101)
- Mechanical concurrency-risk Guard adapters land in **T17**; until then ACTIVE_TASK evidence + this pack are the gate
