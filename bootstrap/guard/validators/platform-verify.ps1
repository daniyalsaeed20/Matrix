#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: platform verification honesty (T17). BLOCK false-pass on unsupported hosts.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$pv = Get-M4trixGuardProp $Task "platformVerification"
if ($null -eq $pv) {
  return (New-M4trixGuardCheck -Name "platform-verify" -Ok $true -Severity "BLOCK" -Warnings @("platform-verify idle — platformVerification absent"))
}

$errors = New-Object System.Collections.Generic.List[string]
$props = @($pv.PSObject.Properties)
foreach ($p in $props) {
  if ($null -eq $p) { continue }
  $platform = [string]$p.Name
  $entry = $p.Value
  if ($null -eq $entry) { continue }
  $status = [string](Get-M4trixGuardProp $entry "status")
  $reason = [string](Get-M4trixGuardProp $entry "reason")
  $unsupported = Get-M4trixGuardProp $entry "unsupportedOnHost"
  $isUnsupported = $false
  if ($null -ne $unsupported) {
    if ($unsupported -is [bool]) { $isUnsupported = [bool]$unsupported }
    else { $isUnsupported = ([string]$unsupported -eq "true" -or [string]$unsupported -eq "1") }
  }
  # Also treat hostPlatform mismatch fields
  $claimPass = $status.Trim().ToLowerInvariant() -eq "passed" -or $status.Trim().ToLowerInvariant() -eq "pass"
  if ($claimPass -and $isUnsupported) {
    $errors.Add("platformVerification.$platform status=passed on unsupported host (honesty fail)") | Out-Null
  }
  if ($claimPass -and [string]::IsNullOrWhiteSpace($reason) -eq $false -and $reason -match '(?i)no macOS|unsupported|blocked|windows host|linux host') {
    $errors.Add("platformVerification.$platform claims passed but reason indicates unsupported: $reason") | Out-Null
  }
}

# Top-level contradiction: falsePassClaim
$fpc = Get-M4trixGuardProp $Task "platformFalsePassClaim"
if ($null -ne $fpc) {
  $isFp = $false
  if ($fpc -is [bool]) { $isFp = [bool]$fpc }
  else { $isFp = ([string]$fpc -eq "true" -or [string]$fpc -eq "1") }
  if ($isFp) {
    $errors.Add("platformFalsePassClaim=true — claimed pass on unsupported platform") | Out-Null
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "platform-verify" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}
return (New-M4trixGuardCheck -Name "platform-verify" -Ok $true -Severity "BLOCK")
