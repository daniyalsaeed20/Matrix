# Environment Readiness and Provisioning implementation

## Architecture

ERP is a lightweight pack-owned contract plus PowerShell 5.1 scripts under `bootstrap/erp/`.

- Pack manifests declare required and optional toolchains, runtimes, SDKs, package managers, project dependencies, and capabilities.
- Discovery records common command availability and versions without reading environment-variable values or secrets.
- Assessment is OS/architecture aware and writes the lightweight `docs/sdlc/ENV_STATE.json` record.
- Planning selects exact host-compatible install methods and refuses sources outside the fixed allowlist.
- Provisioning binds execution to a SHA256 fingerprint and re-checks every item against the live pack manifest.
- Verification executes operational pack checks and exits nonzero when a mandatory requirement is not ready.

ERP does not install tools during kit bootstrap, run a background service, add an agent, or create a fourth pipeline.

## Usage

```powershell
# Discover
powershell -NoProfile -File bootstrap/erp/Invoke-EnvDiscover.ps1 -OutputPath .tmp/env-inventory.json

# Assess selected task stacks
powershell -NoProfile -File bootstrap/erp/Invoke-EnvAssess.ps1 `
  -KitRoot . -Workspace . -PackIds rust,tauri -Scale module `
  -InventoryPath .tmp/env-inventory.json

# Create a machine-scope plan
powershell -NoProfile -File bootstrap/erp/New-EnvInstallPlan.ps1 `
  -EnvStatePath docs/sdlc/ENV_STATE.json -OutputPath .tmp/env-plan.json

# Verify after provisioning
powershell -NoProfile -File bootstrap/erp/Invoke-EnvVerify.ps1 `
  -KitRoot . -PackIds rust,tauri -OutputPath .tmp/env-verify.json
```

For patch scale, pass only the pack IDs needed by the requested patch. Product and module work assess their approved task stacks. Project dependencies stay project-scoped and are not promoted to machine installs.

## Approval flow

1. Review the generated plan, including exact commands, source, privilege, restart requirement, scope, and `planFingerprint`.
2. Create a **separate** captain approval record file (not part of the plan content fingerprint) with:
   - `by`: `captain`
   - `approvedAtUtc`: ISO-8601 timestamp
   - `planFingerprint`: exact match of the plan content fingerprint
3. Execute machine changes only with **all** of: the approved plan path, `-CaptainApproved`, and `-ApprovalRecordPath <file>`.
4. Provisioning recomputes the fingerprint, rejects forged/mismatched/missing approval records, rejects scope/source/command drift, and binds each item back to the current live pack.
5. Use `-DryRun` to inspect execution without mutation.
6. Guard `env-readiness` requires the same separate `approvalRecord` binding when a machine plan is marked executed; mandatory `UNKNOWN` readiness cannot support `claimsEnvironmentVerified`.

Project-local plans may use `-ProjectLocalOnly`; that switch rejects any machine-scope item. All executable install sources must match the fixed allowlist in `ErpCommon.ps1`.

**Honesty note:** This remains a process gate (like other Guard approvals), not an OS sandbox or cryptographic captain identity. It prevents accidental/self-approve execution paths and binds approval to the exact plan fingerprint.

## Behavioural verification

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File bootstrap/erp/Invoke-ErpBehaviouralTests.ps1 -KitRoot .
```

The suite labels live versus fixture checks and covers the 24 approved safety/readiness scenarios, including missing and incompatible tools, unsupported hosts, source refusal, fingerprint modification, approval rejection, scope drift, dry-run, and a controlled no-op project-local discover-to-verify flow.
