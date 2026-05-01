param(
  [ValidateSet("baseline", "agent", "agent-minimal", "gbnf-proxy")]
  [string]$Mode = "baseline"
)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$template = switch ($Mode) {
  "agent" { "config\pi-models.local-qwen.agent.json" }
  "agent-minimal" { "config\pi-models.local-qwen.agent-minimal.json" }
  "gbnf-proxy" { "config\pi-models.local-qwen-gbnf-proxy.json" }
  default { "config\pi-models.local-qwen.json" }
}
$source = Join-Path $root $template
$targetDir = Join-Path $HOME ".pi\agent"
$target = Join-Path $targetDir "models.json"

if (-not (Test-Path $source)) { throw "Template not found: $source" }
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null

if (Test-Path $target) {
  $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
  $backup = Join-Path $targetDir "models.json.bak.$stamp"
  Copy-Item -LiteralPath $target -Destination $backup
  Write-Host "Backed up existing models.json to: $backup"
}

$json = Get-Content -Raw -Path $source
$null = $json | ConvertFrom-Json
[System.IO.File]::WriteAllText($target, $json, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "Wrote Pi config: $target"
Write-Host "Next:"
if ($Mode -eq "gbnf-proxy") {
  Write-Host "  Start baseline llama-server: .\scripts\02-start-qwen-server.ps1"
  Write-Host "  Start proxy: .\scripts\07-start-gbnf-proxy.ps1"
  Write-Host "  pi"
  Write-Host "  /model"
  Write-Host "  select local-qwen-gbnf"
} elseif ($Mode -eq "agent") {
  Write-Host "  Start agent server: .\scripts\02-start-qwen-server-agent.ps1"
  Write-Host "  pi"
  Write-Host "  /model"
  Write-Host "  select local-qwen-agent"
} elseif ($Mode -eq "agent-minimal") {
  Write-Host "  Start fallback server: .\scripts\02-start-qwen-server-agent-nothink.ps1"
  Write-Host "  pi"
  Write-Host "  /model"
  Write-Host "  select local-qwen-agent-minimal"
} else {
  Write-Host "  Start llama-server: .\scripts\02-start-qwen-server.ps1"
  Write-Host "  pi"
  Write-Host "  /model"
  Write-Host "  select local Qwen"
}
