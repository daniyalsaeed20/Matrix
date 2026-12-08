# Svelte — security

On-demand pack reference (PKG-SV). Not always-on. Escalate auth/PII/payments/native capabilities to **m4trix-security**.

## Guidance

- Treat `{@html ...}` and any raw HTML injection as dangerous; sanitize or avoid
- Do not trust client-only checks for authorization
- Secrets stay out of frontend bundles; use env patterns appropriate to the host (Vite/Tauri)
- When composing with Tauri, presentation is not authoritative business logic — IPC contracts and capabilities belong to the `tauri` pack

## CMP-004 reminder

A Svelte+Vite app is not automatically a Node backend. Do not assume filesystem or privileged server env in the browser/webview without the matching runtime pack and threat model.
