# Revised T20 plan — RC packaging + captain activation

**Status:** Proposal only — **not approved**  
**Supersedes:** thin ACTIVE_TASK T20 plan that assumed immediate `3.0.0` without verification findings  
**Depends on:** T19 accepted + this verification pack

## Proposed version

Prefer **`3.0.0-rc.1`** if `bootstrap/package-source.ps1` and `install-globals.ps1` accept prerelease VERSION strings (verify in preflight).  
Fallback: **`3.0.0`** with mandatory `RC_LIMITATIONS_3.0.0.md` listing platform + audit residuals.

## Preconditions (gate)

- [ ] Captain risk-accept or fix **DEP-01** (libsqlite3-sys advisory)  
- [ ] Captain decide **ERP**: defer to backlog vs block GA (recommend **defer for RC**, implement post-RC if approved)  
- [ ] Document macOS BLOCKED + Swift N/A on Windows in RC limitations  
- [ ] Working-tree hygiene: ignore noise; include pack/agent/Guard/pilot fixes  
- [ ] Always-on still ≤13804 after any last doc edits  

## Execution steps (after Approve plan T20)

1. Set `VERSION` to chosen RC string.  
2. `package-source.ps1` → `dist/matrix-kit-<ver>-src.zip` + integrity evidence.  
3. Retain `dist/matrix-kit-2.0.0-src.zip`.  
4. Ship `ROLLBACK_*.md`, `RC_LIMITATIONS_*.md`, release notes.  
5. `_pilot/v3_activation/` checklist + preflight (backup kit.json/hooks/USER_RULES).  
6. **Captain** runs `install-globals.ps1 -Fresh` (agent must not).  
7. Post-verify: kit.json version, 20 agents, skills/hooks, always-on bytes, smoke.  
8. CompletionGate; stop for `accept Task T20`.  
9. **No** product auto-apply / AutoApplyWorkspaces.

## Explicit non-goals for T20

- ERP implementation  
- MATRIX desktop product  
- Unrelated stacks  
- Agent-run Fresh  

## Acceptance criteria (revised)

1. VERSION + zip + integrity evidence for RC  
2. 2.0.0 zip retained + rollback doc  
3. RC_LIMITATIONS lists: macOS BLOCKED, DEP-01 disposition, ERP deferred/approved, globals gap closed by Fresh  
4. Captain Fresh only; post-verify 20 agents + version match  
5. No workspace product apply  
6. CompletionGate ok; stop for accept
