# Swift — anti-patterns

On-demand pack reference (PKG-SW + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Force Tauri on pure Swift** — requiring a Tauri/webview shell for an SPM or native Xcode app that does not need it
2. **Force-unwrap sprawl** — `!` / `try!` on recoverable or untrusted paths in shipped code
3. **Unstructured concurrency chaos** — detached tasks / shared mutable state without actors or clear ownership
4. **Skip tests** — claiming done while critical changed paths lack Swift Testing or XCTest coverage
5. **Silent heavy enable** — treating Swift markers as authorisation without captain approval (CMP-002)
6. **Linux pretend** — claiming Apple-framework behaviour on Linux Swift hosts without gates/evidence

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
