# Tauri — coding

On-demand pack reference (PKG-TA). Not always-on.

## Everyday

- Keep command handlers thin: validate → call domain → map errors; no giant “god” commands
- Prefer typed invoke payloads (TS/Rust) over loosely typed `any` / untyped JSON bags
- Register only commands the product needs; prune dead invoke targets
- Prefer capability-scoped plugins over broad custom shell/FS helpers
- Window labels and capability assignments stay explicit and reviewed together

## Toolchain (touched scope)

- Follow `rust` pack fmt/clippy/tests for `src-tauri` Rust changes when rust is enabled
- Frontend invoke clients: keep types in sync with the IPC contract artifact when the surface changes
- Do not claim packaging/signing done without host-supported evidence

## Existing apps

Tighten capabilities/CSP/IPC in files you touch. Broad privilege reductions may need captain capability-expansion (or reduction) fingerprints when hashes change.
