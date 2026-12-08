# Design web/desktop — security

On-demand pack reference (PKG-DS). Design pack — limited direct threat surface; still honest about UX that affects security.

## Relevant

- Permission-denied and settings UX are part of the design surface (especially desktop/native) — do not hide or skip deny paths
- Do not instruct bypass of OS protections for “prettier” chrome
- Secrets must never appear in design fixtures, screenshots committed as evidence, or token sample values

## Out of scope here

Capability/CSP/IPC hardening → `tauri` / Guard (later tasks). Auth/PII → security agent when those surfaces change.
