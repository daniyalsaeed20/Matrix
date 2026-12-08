# macos-native — native API approvals hook (PKG-MAC)

On-demand pack reference. Mechanical Guard `native-permission` adapter shipped in **T17**; keep instruction + evidence hooks.

## Rule

When a task **uses or expands** sensitive macOS API classes:

1. Prefer the **smallest** API / entitlement set that satisfies the AC.
2. Sensitive classes include (non-exhaustive): Accessibility, ScreenCaptureKit / screen recording, Keychain access beyond standard app items, privileged XPC helpers, broad Apple Events, Full Disk Access-class scopes, and equivalent high privilege.
3. Before claiming `done|accepted`:
   - Captain records a `nativeApiApprovals` entry (apiClass, by, at, permissionCheckEvidence, deniedPathEvidence) in ACTIVE_TASK / DECISIONS (DESIGN §8).
   - Permission-check evidence exists (code path or test that queries authorization).
   - Denied-permission UX / behaviour evidence exists (not happy-path only).
4. **Missing** fingerprint or evidence → **BLOCK** (not advisory).
5. Narrow Notification / pasteboard improvements still need denied/unavailable handling when user-facing, but may be REVIEW rather than full sensitive-class BLOCK when clearly non-elevated — record judgment in ACTIVE_TASK.

## Severity (DESIGN §7.2 / EGM S-B4)

| Check | Class | Signal |
|-------|-------|--------|
| native-api-approval | **BLOCK** | Sensitive API in play without matching `nativeApiApprovals` + permission + denied evidence |

Never treat sensitive native API expansion as advisory-only (GRD-101).

## Out of scope for T14

- Automated TCC/entitlement scan Guard validator (T17)
- Swift↔Rust FFI contract enforcement (T15)
