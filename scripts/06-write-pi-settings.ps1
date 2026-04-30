param(
  [int]$CompactAtTokens = 25000,
  [int]$ContextWindow = 32768
)
$ErrorActionPreference = "Stop"

$targetDir = Join-Path $HOME ".pi\agent"
$target = Join-Path $targetDir "settings.json"
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

if ($CompactAtTokens -le 0) { throw "CompactAtTokens must be positive." }
if ($ContextWindow -le $CompactAtTokens) { throw "ContextWindow must be greater than CompactAtTokens." }

$reserveTokens = $ContextWindow - $CompactAtTokens

if (Test-Path $target) {
  try {
    $settings = Get-Content -Raw -Path $target | ConvertFrom-Json
  } catch {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $backup = Join-Path $targetDir "settings.json.bak.$stamp"
    Copy-Item -LiteralPath $target -Destination $backup
    Write-Host "Backed up unparsable settings.json to: $backup"
    $settings = $null
  }
}

if (-not $settings) {
  $settings = [pscustomobject]@{}
}

if (-not $settings.compaction) {
  $settings | Add-Member -NotePropertyName compaction -NotePropertyValue ([pscustomobject]@{}) -Force
}

$settings.compaction | Add-Member -NotePropertyName enabled -NotePropertyValue $true -Force
$settings.compaction | Add-Member -NotePropertyName reserveTokens -NotePropertyValue $reserveTokens -Force
$settings.compaction | Add-Member -NotePropertyName keepRecentTokens -NotePropertyValue 20000 -Force

[System.IO.File]::WriteAllText($target, ($settings | ConvertTo-Json -Depth 12), (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Wrote Pi settings: $target"
Write-Host "Auto-compaction enabled."
Write-Host "Approx trigger: $CompactAtTokens / $ContextWindow tokens"
Write-Host "reserveTokens: $reserveTokens"
