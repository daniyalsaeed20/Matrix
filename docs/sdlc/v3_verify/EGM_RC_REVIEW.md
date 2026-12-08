# EGM Goldfish review — v3 RC readiness

**Date:** 2026-12-08  
**Role:** Goldfish / independent skeptic  
**Isolation:** I am a **fresh Task subagent**. This records fresh-Task isolation only; I do not claim stronger chat-isolated Goldfish isolation.  
**Scope:** Read-only review of the captain-listed evidence and scripts. No implementation, commit, Fresh, or new test execution.

## Verdict

**NOT READY FOR FRESH OR ACTIVATION.**

DEP-01's SQLite vulnerability is credibly remediated, and the Windows pilot has useful build, test, render, and resource evidence. Permanent ERP is not yet a trustworthy captain-gated provisioning path: approval is mutable text excluded from the plan fingerprint, and Guard can accept `UNKNOWN` readiness. Source/version/global state is pre-RC and macOS remains unverified.

Fresh/activation should remain blocked until the BLOCKING findings are fixed and re-tested, MAJOR source-integrity gaps are closed, and the captain separately approves packaging and Fresh.

## Findings

### BLOCKING

#### RC-B01 — ERP approval is not bound to captain authorization

`Get-ErpFingerprint` removes the entire `approval` object. `Invoke-EnvProvision.ps1` then treats `approval.by == "captain"` plus caller-supplied `-CaptainApproved` as authorization. It requires neither `approvedAtUtc` nor a separately controlled approval artifact. Any process able to edit and invoke the plan can add `"by": "captain"` after planning without changing its fingerprint.

The implementation protects plan content from post-plan edits and rebinds commands to the live manifest; it does not prove captain approval. The behavioural suite positively tests approval exclusion from the fingerprint and mutates the approval string itself before dry-run.

Evidence: `bootstrap/erp/ErpCommon.ps1`, `Invoke-EnvProvision.ps1`, and behavioural scenarios 6/18/19/21.

Required before Fresh: enforce a captain-controlled approval record bound to the exact plan fingerprint, require its fields consistently, and test forged, missing, mismatched, and stale approval.

#### RC-B02 — Guard false-passes mandatory `UNKNOWN` readiness

In `env-readiness.ps1`, the branch meant to reject `UNKNOWN` is unreachable: its outer condition excludes `UNKNOWN`, then its inner condition checks for `UNKNOWN`. A mandatory item can remain `UNKNOWN` while `claimsEnvironmentVerified=true` without an item-level error, unless a separately supplied `overall` happens to block it.

Guard also returns idle success when ERP fields and the claim are omitted, including on done-like tasks. That may be opt-in design, but Guard does not independently require ERP evidence for a task that needs it. Published tests cover MISSING and patch scoping, not `UNKNOWN` or required-evidence omission.

Required before Fresh: reject mandatory `UNKNOWN`, add a negative fixture, and define when task stacks require ERP evidence.

### MAJOR

#### RC-M01 — ERP provisioning is implemented but barely live-verified

The suite reports 24/24, but 23 scenarios are fixtures. The sole live scenario only normalizes host OS. Machine provisioning is dry-run only; project-local end-to-end provision/verify uses a controlled fixture kit. No captured live discover → assess → plan → captain approval → machine provision → verify cycle exists against a real pack.

This supports “ERP scripts and fixture behaviours implemented,” not “permanent provisioning operationally proven.” Restart, PATH refresh, partial install, and recovery outcomes remain unproven.

#### RC-M02 — “Trusted source” trusts labels and mutable manifests

`Test-ErpTrustedSource` allowlists source strings, while execution runs PowerShell command text from the live pack manifest. Provisioning proves plan/manifest equality, not that an allowlisted label corresponds to the command or that the manifest came from an integrity-verified release. A modified manifest can pair `winget:<id>` with unrelated command text.

Until packaged-source integrity and stronger command constraints exist, describe this as source-label and live-manifest consistency, not a complete trusted-source boundary.

#### RC-M03 — Source integrity is not at RC state

Evidence records a large uncommitted v3 tree, source/version/workspace/globals still at 2.0.0, stale docs, and globals missing six v3 specialists. No RC package, package integrity artifact, clean checkpoint, or post-Fresh verification exists.

Current docs also conflict chronologically: `CAPTAIN_SUMMARY.md`, `RELEASE_READINESS.md`, and `T20_REVISED_PLAN.md` still describe ERP as missing and DEP-01 as open. Historical records may remain, but the RC gate needs one current authoritative disposition and must verify the exact packaged source.

#### RC-M04 — Existing functionality is only partially preserved

Compose passes 52/52, Guard suites pass, and always-on core bytes remain under the ceiling. This is meaningful regression evidence, not proof across activation or real projects:

- full prior L0–L5 was not rerun;
- globals remain v2/14 agents;
- live routing and real product loops are unproven;
- Guard is process enforcement, not an OS sandbox;
- byte compliance does not prove lower cost or unchanged behavioural quality.

The exact packaged RC needs post-install verification before preservation is claimed.

#### RC-M05 — macOS/Swift/FFI remains unverified

Evidence is explicitly Windows-only. Swift, native macOS APIs, permissions, packaging, and Swift↔Rust FFI have no live host proof. For RC this requires a prominent Windows-only limitation or dedicated macOS verification before broader activation.

### MINOR

#### RC-N01 — DEP-01 is fixed; “audit clean” needs qualification

The lock resolves `rusqlite 0.41.1` and `libsqlite3-sys 0.39.1`; runtime SQLite is 3.54.1 with FTS5; cargo audit reports zero known vulnerabilities. This credibly closes RUSTSEC-2026-0459.

Audit also emits the allowed `chrono 0.4.45` unmaintained warning (RUSTSEC-2026-0543). Accurate wording is **“zero known vulnerabilities, one unmaintained warning,”** not unqualified “clean.” The warning does not reopen DEP-01, but is residual maintenance risk.

#### RC-N02 — Window startup is not repeated usability proof

Five launches produced a non-zero titled window handle and six WebView2 children. One screenshot credibly proves one release launch rendered expected UI. Startup, however, is handle creation; `usable=true` lacks interaction, content-ready timing, accessibility, or repeated visual checks.

Claim native process/window/WebView startup plus one rendered capture—not successful user flows on every sample.

#### RC-N03 — Performance is recorded, not passed

The report honestly discloses five fresh-process launches without cache flushing and no universal budget. Median 63.45 ms measures handle creation, not interactive readiness. Memory is one sample: about 28.74 MiB main-process working set versus about 393.53 MiB process-tree working set and 171.20 MiB private bytes.

“Performance sampling: PASS” implies a threshold that does not exist. Prefer **RECORDED**, and always retain process-tree figures rather than quoting only the main process.

### ADVISORY

#### RC-A01 — ERP compatibility semantics are narrow

The semver helper supports simple single ranges and simplified `~`/`^` behaviour, not general ecosystem range semantics. Keep manifests within tested grammar or expand deliberately.

#### RC-A02 — Evidence chronology needs explicit supersession

Pre-remediation findings are useful history, but summaries should identify which later artifact supersedes each status. Otherwise reviewers can reasonably derive contradictory release states from the approved evidence set.

## Claim-by-claim disposition

1. **DEP-01:** vulnerability remediation accepted; warning-free audit rejected.
2. **Permanent ERP:** implementation/fixtures accepted; secure approval binding and live provisioning proof rejected.
3. **Guard env-readiness:** MISSING and task-scope fixtures accepted; `UNKNOWN` handling rejected.
4. **Native Windows:** build/launch/render accepted; repeated usable-UI claim rejected.
5. **Performance:** measurements accepted as local samples only; no pass/budget conclusion.
6. **Preservation:** compose/Guard/bytes regression evidence accepted; activation-wide preservation unproven.
7. **Source integrity / RC:** rejected pending packaged checkpoint, integrity evidence, current status, and post-install checks.
8. **macOS:** unverified; must remain an explicit limitation.
9. **Fresh/activation:** **remain blocked**.

## Release gate recommendation

Do not approve Fresh. After RC-B01 and RC-B02 are fixed, rerun ERP/Guard negative tests, generate and integrity-check the exact RC package, reconcile current readiness status, and obtain explicit captain approvals. Fresh remains a separate captain action followed by version, 20-agent, Guard/Compose/always-on, rollback, and platform-limitation verification.
