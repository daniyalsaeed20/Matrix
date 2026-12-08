# TypeScript — security

On-demand pack reference (PKG-TS). Not always-on. Escalate sensitive auth/PII/payments to **m4trix-security**.

## Trust boundaries

- Compile-time types are **not** authentication or authorization
- Parse and validate all external input (query/body, IPC payloads, env, deserialization) before use
- Never embed secrets in source or client bundles; use env / secret stores
- Avoid `eval`, dynamic `Function`, and unchecked `as` casts on attacker-controlled data

## CMP-004 reminder

A TypeScript frontend is not automatically a Node backend. Do not open server-side trust assumptions (filesystem, privileged env) in browser/webview TS without the matching runtime pack and threat model.
