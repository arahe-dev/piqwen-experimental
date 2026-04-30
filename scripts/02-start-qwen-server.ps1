param()
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

$server = $env:LLAMA_SERVER_EXE
$model = $env:QWEN_GGUF
$hostName = if ($env:QWEN_HOST) { $env:QWEN_HOST } else { "127.0.0.1" }
$port = if ($env:QWEN_PORT) { $env:QWEN_PORT } else { "8080" }
$ctx = if ($env:QWEN_CTX) { $env:QWEN_CTX } else { "32768" }
$nPredict = if ($env:QWEN_N_PREDICT) { $env:QWEN_N_PREDICT } else { "8192" }
$alias = if ($env:QWEN_MODEL_ALIAS) { $env:QWEN_MODEL_ALIAS } else { "qwen3.6-35b-a3b-local" }
$specType = if ($env:QWEN_SPEC_TYPE) { $env:QWEN_SPEC_TYPE.Trim().ToLowerInvariant() } else { "none" }
$specN = if ($env:QWEN_SPEC_NGRAM_N) { $env:QWEN_SPEC_NGRAM_N } else { "24" }
$specM = if ($env:QWEN_SPEC_NGRAM_M) { $env:QWEN_SPEC_NGRAM_M } else { "48" }
$draftMin = if ($env:QWEN_DRAFT_MIN) { $env:QWEN_DRAFT_MIN } else { "48" }
$draftMax = if ($env:QWEN_DRAFT_MAX) { $env:QWEN_DRAFT_MAX } else { "64" }

if ($hostName -ne "127.0.0.1") { throw "Refusing non-local host '$hostName'. Use 127.0.0.1." }
if (-not (Test-Path $server)) { throw "llama-server.exe not found: $server" }
if (-not (Test-Path $model)) { throw "Qwen GGUF not found: $model" }

$previousNativeErrorPreference = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$help = & $server --help 2>&1 | Out-String
$ErrorActionPreference = $previousNativeErrorPreference
function Has-Flag([string]$Pattern) { return ($help -match [regex]::Escape($Pattern)) }

$args = @(
  "-m", $model,
  "--host", $hostName,
  "--port", $port,
  "--ctx-size", $ctx,
  "-n", $nPredict,
  "--threads", "14",
  "--threads-batch", "14",
  "--n-gpu-layers", "50"
)

if (Has-Flag "--alias") { $args += @("--alias", $alias) }
if (Has-Flag "--flash-attn") { $args += @("--flash-attn", "on") } elseif (Has-Flag "-fa") { $args += @("-fa", "on") }
if (Has-Flag "-ctk") { $args += @("-ctk", "q4_0") }
if (Has-Flag "-ctv") { $args += @("-ctv", "q4_0") }
if (Has-Flag "--n-cpu-moe") { $args += @("--n-cpu-moe", "32") } elseif (Has-Flag "--cpu-moe") { $args += @("--cpu-moe", "32") }

$activeSpec = "none"
if ($specType -and $specType -ne "none") {
  if (-not (Has-Flag "--spec-type")) {
    Write-Warning "QWEN_SPEC_TYPE=$specType requested, but this llama-server --help does not show --spec-type. Continuing without speculation."
  } elseif ($specType -eq "ngram-mod") {
    $args += @("--spec-type", "ngram-mod")
    if (Has-Flag "--spec-ngram-size-n") {
      $args += @("--spec-ngram-size-n", $specN)
    } else {
      Write-Warning "ngram-mod requested, but --spec-ngram-size-n is not shown in --help."
    }
    if (Has-Flag "--spec-ngram-size-m") {
      $args += @("--spec-ngram-size-m", $specM)
    }
    if (Has-Flag "--draft-min") {
      $args += @("--draft-min", $draftMin)
    } else {
      Write-Warning "ngram-mod requested, but --draft-min is not shown in --help."
    }
    if (Has-Flag "--draft-max") {
      $args += @("--draft-max", $draftMax)
    } else {
      Write-Warning "ngram-mod requested, but --draft-max is not shown in --help."
    }
    $activeSpec = "ngram-mod"
  } elseif ($specType -eq "ngram-simple") {
    $args += @("--spec-type", "ngram-simple")
    if (Has-Flag "--draft-max") {
      $args += @("--draft-max", $draftMax)
    } else {
      Write-Warning "ngram-simple requested, but --draft-max is not shown in --help."
    }
    $activeSpec = "ngram-simple"
  } else {
    Write-Warning "Unknown QWEN_SPEC_TYPE '$specType'. Allowed: none, ngram-simple, ngram-mod. Continuing without speculation."
  }
}

# If your llama-server supports it and Qwen thinking tags leak, try:
# --chat-template-kwargs '{\"preserve_thinking\":false}'

$cmdLine = '"' + $server + '" ' + ($args | ForEach-Object { if ($_ -match "\s") { '"' + $_ + '"' } else { $_ } }) -join " "
Write-Host "Starting llama-server:"
Write-Host "Speculative decoding mode: $activeSpec"
Write-Host $cmdLine

& $server @args
