param(
  [switch]$PrintArgsOnly,
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Rest
)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
. (Join-Path $root "config\qwen-server.agent-highctx-safe.env.ps1")
$forward = @()
if ($PrintArgsOnly) { $forward += "-PrintArgsOnly" }
$forward += $Rest
& (Join-Path $root "scripts\02-start-qwen-server.ps1") @forward
