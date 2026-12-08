# V3 Verify — Permanent Environment Readiness & Provisioning (Phases J / §14)

**Status: IMPLEMENTED (captain-approved).**

## Audit verdict

The original audit below records the pre-implementation baseline. ERP is now implemented through the pack environment contract, discovery, assessment, fingerprinted planning, captain-gated provisioning, operational verification, and behavioural fixtures.

| Capability | Classification | Evidence |
|------------|----------------|----------|
| Detect stack from project files | **FULLY IMPLEMENTED** | `bootstrap/Compose-Stacks.ps1`, pack `detect`, fixtures (52/52 PASS this run) |
| Recommend technology / architecture | **PARTIALLY** | Architect + research skill + pack refs; not an automated selector |
| Install Matrix rules/agents | **FULLY IMPLEMENTED** | `install-globals.ps1`, `apply-to-workspace.ps1` |
| Detect installed host toolchains | **PARTIALLY** | Pilot `Invoke-PilotVerify.ps1` only; no kit-wide doctor |
| Version compatibility matrix | **MISSING** | Pack `compat` is pack-vs-pack, not toolchain minors |
| Misconfigured PATH/SDK detection | **MISSING** | — |
| Installation plan artifact | **MISSING** | Policy text only (B-02 / PRD) |
| Captain approval for machine installs | **PARTIALLY** | Process/policy; no structured ERP plan fingerprint |
| Execute approved toolchain install | **MISSING** | Deliberate historical non-goal; this verify exercise is one-off authorised |
| Operational readiness verify | **PARTIALLY** | smoke, platform-verify honesty, pilot probes |
| Drift detection / recovery | **MISSING** | pipeline-recovery ≠ env drift |
| Stack manifest toolchain contract | **MISSING** | `pack-manifest.schema.json` has no environment block |

**Distinction (locked):** Detecting `Cargo.toml` ≠ installing rustup/MSVC.

## Implemented architecture

Name: **Environment Readiness and Provisioning (ERP)** — lightweight shared mechanism + pack adapters.

### A. Schema extension (smallest)

Add optional `environment` object to pack manifests / schema:

```json
{
  "environment": {
    "required": [
      {
        "id": "rustc",
        "kind": "toolchain",
        "semverRange": ">=1.78",
        "detect": { "commands": ["rustc --version"] },
        "os": ["windows", "macos", "linux"],
        "scope": "machine",
        "install": {
          "methods": [
            {
              "id": "winget-rustup",
              "os": ["windows"],
              "source": "winget:Rustlang.Rustup",
              "commands": ["winget install --id Rustlang.Rustup -e ..."],
              "privilege": "user",
              "restart": false
            }
          ]
        },
        "verify": { "commands": ["rustc --version", "cargo --version"] },
        "limitations": []
      }
    ],
    "optional": [],
    "unsupportedOn": []
  }
}
```

Validate plans; **never** execute arbitrary commands from untrusted project config.

### B. Shared scripts (proposed paths)

| Script | Role |
|--------|------|
| `bootstrap/erp/Invoke-EnvDiscover.ps1` | Host inventory (no secrets) |
| `bootstrap/erp/Invoke-EnvAssess.ps1` | Classify READY/MISSING/INCOMPATIBLE/MISCONFIGURED/OPTIONAL/UNSUPPORTED/UNKNOWN |
| `bootstrap/erp/New-EnvInstallPlan.ps1` | Consolidated plan JSON + human summary |
| `bootstrap/erp/Invoke-EnvProvision.ps1` | Execute **only** captain-approved plan fingerprint |
| `bootstrap/erp/Invoke-EnvVerify.ps1` | Operational smoke after install |
| `docs/sdlc/ENV_STATE.json` | Lightweight project readiness record (no secrets) |

### C. Pipeline integration

| Scale | Behaviour |
|-------|-----------|
| product | Full assess for approved stack before implementation needing those tools |
| module | Prerequisites for module stacks only |
| patch | Lightweight task-specific check; no full machine audit |
| recovery | Treat missing/misconfigured toolchain as env root cause |

No fourth pipeline.

### D. Guard (minimal)

| Validator | Severity | Checks |
|-----------|----------|--------|
| `env-readiness` | BLOCK when mandatory toolchain required by task stacks is MISSING/INCOMPATIBLE and claim says verified | Evidence of assess + verify |
| approval bind | BLOCK | Machine install plan fingerprint matches captain approval |

Task-aware: Svelte styling patch must not require Swift.

### E. Agent responsibilities (extend, don't multiply)

| Role | Owner |
|------|-------|
| Stack selection | architect |
| Compat/licence/source research | engineering-research |
| Concrete prerequisites | relevant implementer |
| Plan + MODE SWITCH approval | scrum / coordination |
| Execute approved plan | authorised shell (same session) |
| Readiness confirmation | verifier |
| Evidence enforcement | Guard |

**Do not** add a permanent performance or ERP-only agent unless findings force it.

### F. Behavioural AC (fixtures + live)

Cover directive §14.14 scenarios 1–24 with safe fixtures for destructive cases; live installs only under approved plans.

### G. Constraints

- No install-everything on kit install
- No silent machine changes
- No background service / OS package-manager replacement
- Preserve always-on budget
- Preserve install-globals / apply / rollback
- Distinguish **permanent ERP** from **this one-time authorised verify install**

## Implementation backlog (approved and implemented)

| ID | Item |
|----|------|
| ERP-01 | Schema `environment` + Validate-StackRegistry |
| ERP-02 | Discover / Assess / Plan / Provision / Verify scripts |
| ERP-03 | `ENV_STATE.json` template + ACTIVE_TASK hooks |
| ERP-04 | Pipeline notes (product/module/patch/recovery) |
| ERP-05 | Guard `env-readiness` + fixtures |
| ERP-06 | Pack adapters for rust/tauri/node/flutter/python/swift (os-aware) |
| ERP-07 | Behavioural fixture suite |
| ERP-08 | Docs: HOW_MATRIX_WORKS + INSTALL ERP section |

Captain approval was granted for the consolidated ERP directive. The implementation deliberately adds no specialist agent, background service, or pipeline.
