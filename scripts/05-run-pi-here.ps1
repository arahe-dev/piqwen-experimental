param()
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
$writeConfig = Join-Path $root "scripts\04-write-pi-config.ps1"
$writeSettings = Join-Path $root "scripts\06-write-pi-settings.ps1"
if (Test-Path $config) { . $config }

$pi = Get-Command pi -ErrorAction SilentlyContinue
if (-not $pi) {
  $npmBin = Join-Path $env:APPDATA "npm"
  if (Test-Path $npmBin) { $env:Path += ";$npmBin" }
}
if (-not (Get-Command pi -ErrorAction SilentlyContinue)) { throw "pi not found. Run scripts\01-install-pi.ps1 first." }

$hostName = if ($env:QWEN_HOST) { $env:QWEN_HOST } else { "127.0.0.1" }
$port = if ($env:QWEN_PORT) { $env:QWEN_PORT } else { "8080" }

try {
  $null = Invoke-RestMethod -Uri "http://${hostName}:${port}/v1/models" -Method Get -TimeoutSec 3
} catch {
  throw "Local Qwen endpoint is not responding at http://${hostName}:${port}/v1. Start scripts\02-start-qwen-server.ps1 first."
}

if (Test-Path $writeConfig) {
  & powershell -ExecutionPolicy Bypass -File $writeConfig | Out-Null
}
if (Test-Path $writeSettings) {
  & powershell -ExecutionPolicy Bypass -File $writeSettings | Out-Null
}

Write-Host "Run this inside the repo you want Pi to edit, not inside piqwen unless testing."
pi --provider local-qwen --model qwen3.6-35b-a3b-local
