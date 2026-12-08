# Release blockers checklist (T19 → T20)

Authority: locked product REQUIREMENTS/DESIGN + v2 RB-01…RB-10 pattern. Captain risk-accept cannot convert a blocker into a pass.

| ID | Blocker | Status | Evidence / notes |
|----|---------|--------|------------------|
| RB-01 | Accepted regression in protected eval behaviours | clear | L3-REGRESSION + L4-SMOKE |
| RB-02 | Uncontrolled repeated implementation loops | clear | L3-RECOVERY |
| RB-03 | Unauthorized scope expansion (Guard cases) | clear | L1 Guard + L3-GUARD-COMPLETE |
| RB-04 | Unauthorized architectural restructuring | clear | L3-PROP proportionality |
| RB-05 | False verification claims | clear | L3-VISUAL/APPROVAL + integrated omit-mandatory refuse |
| RB-06 | Unresolved mandatory security blockers | clear | No open Critical/High in T19 kit regression scope; T18 security PASS cited |
| RB-07 | Invalid approval-state handling | clear | L3-APPROVAL fingerprint ± |
| RB-08 | Undocumented mandatory validation bypass | clear | GUARD_BYPASS_MATRIX.md + L3-GUARD-COMPLETE (GRD-103) |
| RB-09 | Install/migration defect risking hooks/SDLC/globals | clear | L4-REL `Invoke-Rel002Fixtures` re-run |
| RB-10 | Breakage of previously supported stack capabilities | clear | L0 registry + L2 compose + L4 smoke (flutter/nodejs apply) |

## L6 pilot (acceptable limitations — not blockers)

- T18 disposable `_pilot/v3_desktop_reference/` accepted
- macOS/interop `platform:blocked` on Windows (D-03)
- Rust/cargo absent — `cargo test` / `tauri build` blocked honest
- Visual: `functionally_verified_visually_unverified` (no live WebView)

## Acceptable limitations (not blockers)

- `isolation:unproven` (T1 baseline)
- Primary token/cost metrics `unavailable` (CTX-003)
- Optional live Cursor procedures incomplete this session
- VERSION remains **2.0.0** until T20 RC packaging
- No `install-globals -Fresh` during T19

## T20 readiness

Activation/packaging still requires captain `Start Task T20` **and** written go. T19 clear RBs ≠ activation.
