#Requires -Version 5.1
<#
.SYNOPSIS
  Selective subagentStart deny-candidate for Matrix model allow-list (Cost Guard / model governance).

.NOTES
  NOT registered in default hooks/hooks.json. Default behaviour if somehow invoked without
  a recognizable payload: allow (fail-open) so unregistered/unverified hooks do not brick sessions.
  Live-verify before claiming preventive enforcement. See docs/sdlc/GUARD_BYPASS_MATRIX.md.
#>
$ErrorActionPreference = "Continue"

function Get-M4trixModelAllowList {
  $candidates = @()
  if ($env:M4TRIX_KIT_ROOT) {
    $candidates += (Join-Path $env:M4TRIX_KIT_ROOT "ecc-cherry-pick\model-policy.json")
  }
  $scriptDir = $PSScriptRoot
  if ($scriptDir) {
    $kitGuess = Split-Path -Parent $scriptDir
    $candidates += (Join-Path $kitGuess "ecc-cherry-pick\model-policy.json")
  }
  $homeKit = Join-Path $HOME ".cursor\m4trix\kit.json"
  if (Test-Path $homeKit) {
    try {
      $kj = Get-Content $homeKit -Raw | ConvertFrom-Json
      if ($kj.kitRoot) {
        $candidates += (Join-Path $kj.kitRoot "ecc-cherry-pick\model-policy.json")
      }
    } catch { }
  }
  foreach ($p in $candidates) {
    if ($p -and (Test-Path $p)) {
      try {
        $pol = Get-Content $p -Raw | ConvertFrom-Json
        if ($pol.allowList) { return @($pol.allowList) }
      } catch { }
    }
  }
  # Fallback locked allow-list (Captain DECISION 2026-12-10)
  return @("grok-4.7-medium", "grok-4.7-low", "gpt-6.2-sol-medium")
}

$raw = ""
try {
  $raw = [Console]::In.ReadToEnd()
} catch { }

$permission = "allow"
$agentMessage = $null

try {
  if ($raw -and $raw.Trim().Length -gt 0) {
    $payload = $raw | ConvertFrom-Json
    $model = $null
    if ($payload.model) { $model = [string]$payload.model }
    elseif ($payload.agent -and $payload.agent.model) { $model = [string]$payload.agent.model }
    elseif ($payload.subagent -and $payload.subagent.model) { $model = [string]$payload.subagent.model }
    elseif ($payload.input -and $payload.input.model) { $model = [string]$payload.input.model }

    $isMatrix = $false
    $typeName = $null
    foreach ($prop in @("subagent_type", "subagentType", "agentType", "name", "type")) {
      if ($payload.PSObject.Properties.Name -contains $prop -and $payload.$prop) {
        $typeName = [string]$payload.$prop
        break
      }
    }
    if (-not $typeName -and $payload.agent -and $payload.agent.name) {
      $typeName = [string]$payload.agent.name
    }
    if ($typeName -and $typeName -match '^m4trix-') { $isMatrix = $true }

    if ($isMatrix) {
      $allow = Get-M4trixModelAllowList
      if (-not $model -or $model -eq "inherit" -or ($allow -notcontains $model)) {
        $permission = "deny"
        $agentMessage = "m4tr!x Cost Guard: Matrix subagent model must be an allow-listed slug (default grok-4.7-medium). Got: $(if ($model) { $model } else { '<omitted/inherit>' }). Ask captain; no silent substitute."
      }
    }
  }
} catch {
  # Fail-open on parse errors while unregistered / unverified
  $permission = "allow"
}

if ($agentMessage) {
  $escaped = $agentMessage.Replace('\', '\\').Replace('"', '\"')
  Write-Output ("{ `"permission`": `"$permission`", `"agentMessage`": `"$escaped`" }")
} else {
  Write-Output ("{ `"permission`": `"$permission`" }")
}
exit 0
