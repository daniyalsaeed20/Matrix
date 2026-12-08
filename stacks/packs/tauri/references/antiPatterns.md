# Tauri — anti-patterns

On-demand pack reference (PKG-TA + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Unrestricted native scopes** — broad FS/shell/open-external/HTTP without `capabilityApprovals` fingerprint
2. **CSP off / dangerous bypass** — disabled CSP, empty/permissive policy, or `dangerousDisableAssetCspModification` without justification
3. **IPC without contract** — command surface change missing contract artifact + boundary-test evidence
4. **UI as authority** — security-sensitive decisions only in the webview
5. **Silent heavy enable** — treating `tauri.conf.json` detect as authorisation without captain approval (CMP-002)
6. **Plugin sprawl** — adding plugins “just in case” with unused capability surface

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
