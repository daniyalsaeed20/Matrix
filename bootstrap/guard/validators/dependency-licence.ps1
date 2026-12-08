#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: dependency/licence governance (T17 / DESIGN §7.3). REVIEW/BLOCK.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$findings = Get-M4trixGuardProp $Task "licenceFindings"
if ($null -eq $findings) {
  return (New-M4trixGuardCheck -Name "dependency-licence" -Ok $true -Severity "REVIEW" -Warnings @("dependency-licence idle — licenceFindings absent"))
}

$errors = New-Object System.Collections.Generic.List[string]
$reviewMsgs = New-Object System.Collections.Generic.List[string]

foreach ($f in @($findings)) {
  if ($null -eq $f) { continue }
  $cls = [string](Get-M4trixGuardProp $f "class")
  $msg = [string](Get-M4trixGuardProp $f "message")
  if ([string]::IsNullOrWhiteSpace($msg)) {
    $dep = [string](Get-M4trixGuardProp $f "dependency")
    $msg = "licence finding: $dep ($cls)"
  }
  $c = $cls.Trim().ToLowerInvariant()
  switch -Regex ($c) {
    '^(copyleft-kit|gpl-kit|agpl-kit|apple-assets|proprietary-kit)$' {
      $errors.Add("BLOCK licence class '$cls': $msg") | Out-Null
    }
    '^(unknown|missing|copyleft-app|gpl-app|agpl-app|ambiguous)$' {
      $reviewMsgs.Add($msg) | Out-Null
    }
    default {
      # OSI-friendly / allow classes are informational
      if ($c -match '^(block|forbidden)') {
        $errors.Add($msg) | Out-Null
      } elseif ($c -match '^(review|warn)') {
        $reviewMsgs.Add($msg) | Out-Null
      }
    }
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "dependency-licence" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}

if ($reviewMsgs.Count -gt 0) {
  $combined = $reviewMsgs -join "; "
  return (Resolve-M4trixGuardReviewFinding -Name "dependency-licence" -Message $combined -Task $Task)
}

return (New-M4trixGuardCheck -Name "dependency-licence" -Ok $true -Severity "REVIEW")
