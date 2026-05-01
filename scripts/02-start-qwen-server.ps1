param(
  [switch]$PrintArgsOnly
)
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
$batchSize = if ($env:QWEN_BATCH_SIZE) { $env:QWEN_BATCH_SIZE.Trim() } else { "" }
$ubatchSize = if ($env:QWEN_UBATCH_SIZE) { $env:QWEN_UBATCH_SIZE.Trim() } else { "" }
$noContextShift = if ($env:QWEN_NO_CONTEXT_SHIFT) { $env:QWEN_NO_CONTEXT_SHIFT.Trim().ToLowerInvariant() } else { "false" }
$alias = if ($env:QWEN_MODEL_ALIAS) { $env:QWEN_MODEL_ALIAS } else { "qwen3.6-35b-a3b-local" }
$skipChatParsing = if ($env:QWEN_SKIP_CHAT_PARSING) { $env:QWEN_SKIP_CHAT_PARSING.Trim().ToLowerInvariant() } else { "true" }
$reasoning = if ($env:QWEN_REASONING) { $env:QWEN_REASONING.Trim() } else { "off" }
$reasoningFormat = if ($env:QWEN_REASONING_FORMAT) { $env:QWEN_REASONING_FORMAT.Trim() } else { "none" }
$chatTemplateKwargs = if ($env:QWEN_CHAT_TEMPLATE_KWARGS) { [string]$env:QWEN_CHAT_TEMPLATE_KWARGS } else { "" }
$chatTemplateKwargsNative = if ($chatTemplateKwargs) { $chatTemplateKwargs -replace '"', '\"' } else { "" }
$specType = if ($env:QWEN_SPEC_TYPE) { $env:QWEN_SPEC_TYPE.Trim().ToLowerInvariant() } else { "none" }
$specN = if ($env:QWEN_SPEC_NGRAM_N) { $env:QWEN_SPEC_NGRAM_N } else { "24" }
$specM = if ($env:QWEN_SPEC_NGRAM_M) { $env:QWEN_SPEC_NGRAM_M } else { "48" }
$draftMin = if ($env:QWEN_DRAFT_MIN) { $env:QWEN_DRAFT_MIN } else { "48" }
$draftMax = if ($env:QWEN_DRAFT_MAX) { $env:QWEN_DRAFT_MAX } else { "64" }

$draftMinInt = 0
$draftMaxInt = 0
if ([int]::TryParse($draftMin, [ref]$draftMinInt) -and [int]::TryParse($draftMax, [ref]$draftMaxInt)) {
  if ($draftMinInt -gt $draftMaxInt) {
    Write-Warning "QWEN_DRAFT_MIN ($draftMin) is greater than QWEN_DRAFT_MAX ($draftMax). Setting draft-min to draft-max."
    $draftMin = $draftMax
  }
}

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

if ($batchSize) {
  if (Has-Flag "--batch-size") {
    $args += @("--batch-size", $batchSize)
  } elseif (Has-Flag "-b") {
    $args += @("-b", $batchSize)
  } else {
    Write-Warning "QWEN_BATCH_SIZE=$batchSize requested, but --batch-size/-b is not shown in llama-server --help. Continuing without it."
  }
}

if ($ubatchSize) {
  if (Has-Flag "--ubatch-size") {
    $args += @("--ubatch-size", $ubatchSize)
  } elseif (Has-Flag "-ub") {
    $args += @("-ub", $ubatchSize)
  } else {
    Write-Warning "QWEN_UBATCH_SIZE=$ubatchSize requested, but --ubatch-size/-ub is not shown in llama-server --help. Continuing without it."
  }
}

if ($noContextShift -eq "true") {
  if (Has-Flag "--no-context-shift") {
    $args += @("--no-context-shift")
  } else {
    Write-Warning "QWEN_NO_CONTEXT_SHIFT=true requested, but --no-context-shift is not shown in llama-server --help. Continuing without it."
  }
}

if ($reasoning) {
  if (Has-Flag "--reasoning") {
    $args += @("--reasoning", $reasoning)
  } else {
    Write-Warning "QWEN_REASONING=$reasoning requested, but --reasoning is not shown in llama-server --help. Continuing without it."
  }
}

if ($reasoningFormat) {
  if (Has-Flag "--reasoning-format") {
    $args += @("--reasoning-format", $reasoningFormat)
  } else {
    Write-Warning "QWEN_REASONING_FORMAT=$reasoningFormat requested, but --reasoning-format is not shown in llama-server --help. Continuing without it."
  }
}

if ($chatTemplateKwargs) {
  if (Has-Flag "--chat-template-kwargs") {
    # Windows PowerShell strips embedded JSON quotes when invoking native EXEs.
    # Backslash-escaped quotes survive native argv parsing as JSON quotes.
    $args += @("--chat-template-kwargs", $chatTemplateKwargsNative)
  } else {
    Write-Warning "QWEN_CHAT_TEMPLATE_KWARGS requested, but --chat-template-kwargs is not shown in llama-server --help. Continuing without it."
  }
}

if ($skipChatParsing -eq "true") {
  if (Has-Flag "--skip-chat-parsing") {
    $args += @("--skip-chat-parsing")
  } else {
    Write-Warning "QWEN_SKIP_CHAT_PARSING=true requested, but --skip-chat-parsing is not shown in llama-server --help. Continuing without it."
  }
}

$activeSpec = "none"
if ($specType -and $specType -ne "none") {
  Write-Warning "Experimental speculative decoding requested: $specType. If startup or completions hang, run piqwen stop -Force and fall back to baseline."
  if (-not (Has-Flag "--spec-type")) {
    Write-Warning "QWEN_SPEC_TYPE=$specType requested, but this llama-server --help does not show --spec-type. Continuing without speculation."
  } elseif ($specType -eq "ngram-mod") {
    Write-Warning "ngram-mod has previously hung on this setup. Chosen values: n=$specN, m=$specM, draft-min=$draftMin, draft-max=$draftMax."
    if (-not (Has-Flag "--spec-ngram-size-n")) {
      Write-Warning "ngram-mod requested, but --spec-ngram-size-n is not shown in --help. Continuing without speculation."
    } elseif (-not (Has-Flag "--draft-min")) {
      Write-Warning "ngram-mod requested, but --draft-min is not shown in --help. Continuing without speculation."
    } elseif (-not (Has-Flag "--draft-max")) {
      Write-Warning "ngram-mod requested, but --draft-max is not shown in --help. Continuing without speculation."
    } else {
      $args += @("--spec-type", "ngram-mod")
      $args += @("--spec-ngram-size-n", $specN)
      $args += @("--draft-min", $draftMin)
      $args += @("--draft-max", $draftMax)
      if (Has-Flag "--spec-ngram-size-m") {
        $args += @("--spec-ngram-size-m", $specM)
      } else {
        Write-Warning "ngram-mod requested, but --spec-ngram-size-m is not shown in --help. Skipping M."
      }
      $activeSpec = "ngram-mod"
    }
  } elseif ($specType -eq "ngram-simple") {
    if (-not (Has-Flag "--draft-max")) {
      Write-Warning "ngram-simple requested, but --draft-max is not shown in --help. Continuing without speculation."
    } else {
      Write-Warning "ngram-simple is experimental. Chosen value: draft-max=$draftMax."
      $args += @("--spec-type", "ngram-simple")
      $args += @("--draft-max", $draftMax)
      $activeSpec = "ngram-simple"
    }
  } else {
    Write-Warning "Unknown QWEN_SPEC_TYPE '$specType'. Allowed: none, ngram-simple, ngram-mod. Continuing without speculation."
  }
}

function Format-CommandArg([string]$Arg) {
  if ($Arg -match '[\s{}":,]') {
    return '"' + ($Arg -replace '"', '\"') + '"'
  }
  return $Arg
}

$cmdLine = '"' + $server + '" ' + (($args | ForEach-Object { Format-CommandArg $_ }) -join " ")
Write-Host "Starting llama-server:"
Write-Host "Context: $ctx"
Write-Host "N predict: $nPredict"
Write-Host "Batch size: $batchSize"
Write-Host "UBatch size: $ubatchSize"
Write-Host "No context shift: $noContextShift"
Write-Host "Skip chat parsing: $skipChatParsing"
Write-Host "Reasoning: $reasoning"
Write-Host "Reasoning format: $reasoningFormat"
Write-Host "Chat template kwargs raw: $chatTemplateKwargs"
Write-Host "Chat template kwargs native argv: $chatTemplateKwargsNative"
Write-Host "Speculative decoding mode: $activeSpec"
Write-Host $cmdLine

if ($PrintArgsOnly) {
  Write-Host "Argument array:"
  for ($i = 0; $i -lt $args.Count; $i++) {
    Write-Host ("[{0}] {1}" -f $i, $args[$i])
  }
  exit 0
}

& $server @args
