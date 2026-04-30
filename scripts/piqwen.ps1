param(
  [Parameter(Position = 0)]
  [string]$Command = "run",
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Rest
)
$ErrorActionPreference = "Stop"

$root = "C:\Users\arahe\piqwen"
$scripts = Join-Path $root "scripts"

function Show-Help {
  Write-Host "piqwen commands:"
  Write-Host "  piqwen check    - check node/npm/pi/llama/model paths"
  Write-Host "  piqwen install  - install Pi with npm"
  Write-Host "  piqwen start    - start llama.cpp Qwen server"
  Write-Host "  piqwen ngram-simple - start Qwen server with ngram-simple speculation"
  Write-Host "  piqwen ngram-mod    - start Qwen server with ngram-mod speculation"
  Write-Host "  piqwen test     - test /v1/models and chat completion"
  Write-Host "  piqwen gbnf-test - test direct GBNF support on llama-server"
  Write-Host "  piqwen gbnf-proxy - start local GBNF injector proxy"
  Write-Host "  piqwen bench    - benchmark an active endpoint"
  Write-Host "  piqwen config   - write C:\Users\arahe\.pi\agent\models.json"
  Write-Host "  piqwen settings - set Pi auto-compaction around 25k tokens"
  Write-Host "  piqwen run      - run Pi in current directory"
  Write-Host "  piqwen help     - show this help"
}

switch ($Command.ToLowerInvariant()) {
  "check" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "00-check-prereqs.ps1") @Rest
  }
  "install" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "01-install-pi.ps1") @Rest
  }
  "start" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server.ps1") @Rest
  }
  "ngram-simple" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-ngram-simple.ps1") @Rest
  }
  "ngram-mod" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-ngram-mod.ps1") @Rest
  }
  "test" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "03-test-qwen-endpoint.ps1") @Rest
  }
  "gbnf-test" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "06-test-gbnf-direct.ps1") @Rest
  }
  "gbnf-proxy" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "07-start-gbnf-proxy.ps1") @Rest
  }
  "bench" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "08-benchmark-endpoint.ps1") @Rest
  }
  "config" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "04-write-pi-config.ps1") @Rest
  }
  "settings" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "06-write-pi-settings.ps1") @Rest
  }
  "run" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "05-run-pi-here.ps1") @Rest
  }
  "help" {
    Show-Help
  }
  default {
    Write-Host "Unknown piqwen command: $Command"
    Show-Help
    exit 2
  }
}
