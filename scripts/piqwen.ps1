param(
  [Parameter(Position = 0)]
  [string]$Command = "run",
  [switch]$PrintArgsOnly,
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
  Write-Host "  piqwen agent    - start Qwen server for Pi agent/tool-calling tests"
  Write-Host "  piqwen agent-nothink - start Qwen server for Pi tool-calling without thinking"
  Write-Host "  piqwen agent-highctx-safe - start experimental 65k context agent server"
  Write-Host "  piqwen agent-highctx - start risky experimental 104k context agent server"
  Write-Host "  piqwen ngram-simple - start Qwen server with ngram-simple speculation"
  Write-Host "  piqwen ngram-mod-safe - start Qwen server with ultra-safe ngram-mod speculation"
  Write-Host "  piqwen ngram-mod    - start Qwen server with ngram-mod speculation"
  Write-Host "  piqwen stop     - stop likely piqwen llama-server processes"
  Write-Host "  piqwen smoke <mode> - bounded smoke test: baseline, ngram-simple, ngram-mod-safe, ngram-mod, agent-highctx-safe, agent-highctx"
  Write-Host "  piqwen test     - test /v1/models and chat completion"
  Write-Host "  piqwen gbnf-test - test direct GBNF support on llama-server"
  Write-Host "  piqwen gbnf-proxy - start local GBNF injector proxy"
  Write-Host "  piqwen bench    - benchmark an active endpoint"
  Write-Host "  piqwen debug    - dump one chat completion response structure"
  Write-Host "  piqwen toolcheck - print manual Pi tool-call test steps"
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
  "agent" {
    $forward = @()
    if ($PrintArgsOnly) { $forward += "-PrintArgsOnly" }
    $forward += $Rest
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-agent.ps1") @forward
  }
  "agent-nothink" {
    $forward = @()
    if ($PrintArgsOnly) { $forward += "-PrintArgsOnly" }
    $forward += $Rest
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-agent-nothink.ps1") @forward
  }
  "agent-highctx-safe" {
    $forward = @()
    if ($PrintArgsOnly) { $forward += "-PrintArgsOnly" }
    $forward += $Rest
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-agent-highctx-safe.ps1") @forward
  }
  "agent-highctx" {
    $forward = @()
    if ($PrintArgsOnly) { $forward += "-PrintArgsOnly" }
    $forward += $Rest
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-agent-highctx.ps1") @forward
  }
  "ngram-simple" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-ngram-simple.ps1") @Rest
  }
  "ngram-mod-safe" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-ngram-mod-safe.ps1") @Rest
  }
  "ngram-mod" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "02-start-qwen-server-ngram-mod.ps1") @Rest
  }
  "stop" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "10-stop-qwen-server.ps1") @Rest
  }
  "smoke" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "12-smoke-ngram.ps1") @Rest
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
  "debug" {
    & powershell -ExecutionPolicy Bypass -File (Join-Path $scripts "09-debug-one-completion.ps1") @Rest
  }
  "toolcheck" {
    Write-Host "Terminal 1:"
    Write-Host "  cd C:\Users\arahe\piqwen"
    Write-Host "  piqwen stop -Force"
    Write-Host "  piqwen agent"
    Write-Host ""
    Write-Host "Terminal 2:"
    Write-Host "  cd C:\ivy"
    Write-Host "  pi"
    Write-Host ""
    Write-Host "Inside Pi paste:"
    Write-Host "  Use the bash tool to run exactly this command and then stop:"
    Write-Host ""
    Write-Host "  pwd"
    Write-Host ""
    Write-Host "Pass:"
    Write-Host "  Pi executes bash and returns the working directory."
    Write-Host ""
    Write-Host "Fail:"
    Write-Host "  Pi prints raw <tool_call> XML."
    Write-Host ""
    Write-Host "Fallback:"
    Write-Host "  cd C:\Users\arahe\piqwen"
    Write-Host "  piqwen stop -Force"
    Write-Host "  piqwen agent-nothink"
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
