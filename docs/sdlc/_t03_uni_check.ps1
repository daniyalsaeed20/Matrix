$ErrorActionPreference = 'Stop'
$doc = Get-Content 'ecc-cherry-pick\universal-engineering.md' -Raw
$principles = @(
  'Simplicity', 'Architecture fitness', 'Readability', 'Reuse before create', 'Type safety',
  'Separation of concerns', 'Secure defaults', 'Testability', 'Resource management',
  'Dependency discipline', 'Accessibility', 'Backward compatibility', 'Observability', 'Evidence-based change'
)
$anti = @(
  'Speculative layers', 'Unnecessary dependencies', 'Uncontrolled architecture expansion', 'Fix / regression thrash'
)
$missingP = @($principles | Where-Object { $doc -notmatch [regex]::Escape($_) })
$missingA = @($anti | Where-Object { $doc -notmatch [regex]::Escape($_) })
$copyOk = (Get-FileHash 'ecc-cherry-pick\universal-engineering.md').Hash -eq (Get-FileHash 'docs\sdlc\ecc-reference\universal-engineering.md').Hash
$manifestOk = (Get-Content 'bootstrap\MANIFEST.json' -Raw) -match 'universal-engineering\.md'
$coreTouched = @(git status --short -- 'constitution/project-rules/00-m4trix-os.mdc' 'constitution/project-rules/01-production-bar.mdc' 'constitution/project-rules/02-mode-switching.mdc' 'constitution/project-rules/03-token-discipline.mdc' 'constitution/project-rules/04-code-craft.mdc' 'constitution/project-rules/05-delivery-voice.mdc')
$pipeTouched = @(git status --short -- skills/pipeline-product skills/pipeline-module skills/pipeline-patch skills/pipeline-recovery)
$stacksOk = (Test-Path 'stacks\schema\pack-manifest.schema.json') -and (Test-Path 'bootstrap\Validate-StackRegistry.ps1')
[pscustomobject]@{
  missingPrinciples = $missingP
  missingAnti       = $missingA
  copiesIdentical   = $copyOk
  manifestWired     = [bool]$manifestOk
  coreRulesDirty    = $coreTouched
  pipelinesDirty    = $pipeTouched
  stacksPresent     = $stacksOk
  uni001            = ($missingP.Count -eq 0)
  uni002            = ($missingA.Count -eq 0)
} | ConvertTo-Json -Depth 5
