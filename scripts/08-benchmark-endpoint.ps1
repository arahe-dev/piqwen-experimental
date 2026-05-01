param(
  [string]$BaseUrl = "http://127.0.0.1:8080/v1",
  [string]$Model = "qwen3.6-35b-a3b-local",
  [int]$MaxTokens = 192,
  [int]$RequestTimeoutSec = 60,
  [switch]$NoThink
)
$ErrorActionPreference = "Stop"

$suffix = ""
if ($NoThink) {
  $suffix = "`n`n/no_think`nDo not produce a <think> block. Answer directly and concisely."
}

$prompts = @(
  @{ name = "simple-coding"; text = "Write only a Python add(a,b) function and one print example." },
  @{ name = "schema-repeated-output"; text = "Return exactly three JSON objects, one per line, with fields id, status, path. No markdown." },
  @{ name = "repo-audit-style"; text = "Given this synthetic repo: README.md: local task runner with commands run, verify, replay. src/main.rs: parses CLI commands and dispatches to runner. src/storage.rs: writes result.json and artifacts to sandbox/out. src/policy.rs: blocks shell execution, path traversal, and writes outside sandbox/out. Produce exactly five concrete bullet-point audit findings. Each bullet must mention one file and one improvement. /no_think" },
  @{ name = "code-edit-plan"; text = "Given a CLI tool with commands run, verify, replay, suggest exactly three small code improvements as JSON lines with fields title, files, risk." }
)

function Get-StringField($Object, [string]$Name) {
  if ($null -eq $Object) { return "" }
  $prop = $Object.PSObject.Properties[$Name]
  if ($null -eq $prop -or $null -eq $prop.Value) { return "" }
  return [string]$prop.Value
}

function Get-ObjectKeys($Object) {
  if ($null -eq $Object) { return "" }
  return (($Object.PSObject.Properties | ForEach-Object { $_.Name }) -join ", ")
}

function Get-Preview([string]$Text) {
  if (-not $Text) { return "" }
  if ($Text.Length -gt 300) { return $Text.Substring(0, 300) }
  return $Text
}

function Test-Format([string]$PromptName, [string]$Content) {
  $lines = @($Content -split "`r?`n" | Where-Object { $_.Trim() -ne "" })
  switch ($PromptName) {
    "simple-coding" { return ($Content -match "def\s+add\s*\(") }
    "schema-repeated-output" {
      $jsonish = ($lines | Where-Object { $_.TrimStart() -match '^\{.*\}$' }).Count
      return ($jsonish -ge 3)
    }
    "repo-audit-style" {
      $bullets = ($lines | Where-Object { $_.TrimStart() -match '^[\-*]\s+' }).Count
      $numbered = ($lines | Where-Object { $_.TrimStart() -match '^\d+[\.\)]\s+' }).Count
      return ($bullets -ge 5 -or $numbered -ge 5)
    }
    "code-edit-plan" {
      $jsonish = ($lines | Where-Object { $_.TrimStart() -match '^\{.*\}$' }).Count
      return ($jsonish -ge 3)
    }
    default { return $false }
  }
}

$uri = $BaseUrl.TrimEnd("/") + "/chat/completions"
Write-Host "Endpoint URL: $BaseUrl"
Write-Host "Model: $Model"
Write-Host "Max tokens: $MaxTokens"
Write-Host "Request timeout: $RequestTimeoutSec sec"
Write-Host "NoThink switch: $($NoThink.IsPresent)"

foreach ($prompt in $prompts) {
  $promptText = $prompt.text + $suffix
  $body = @{
    model = $Model
    messages = @(@{ role = "user"; content = $promptText })
    temperature = 0.2
    max_tokens = $MaxTokens
    stream = $false
  } | ConvertTo-Json -Depth 10

  Write-Host ""
  Write-Host "Prompt: $($prompt.name)"
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  try {
    $response = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json" -Body $body -TimeoutSec $RequestTimeoutSec
    $sw.Stop()

    $choice = $response.choices[0]
    $message = $choice.message
    $content = Get-StringField $message "content"
    $reasoningContent = Get-StringField $message "reasoning_content"
    $reasoning = Get-StringField $message "reasoning"
    $finishReason = Get-StringField $choice "finish_reason"
    $completionTokens = if ($response.usage -and $response.usage.completion_tokens) { [int]$response.usage.completion_tokens } else { 0 }
    $totalChars = $content.Length + $reasoningContent.Length + $reasoning.Length

    $wallSec = [math]::Round($sw.Elapsed.TotalSeconds, 2)
    $predictedPerSecond = 0
    $promptPerSecond = 0
    if ($response.timings) {
      if ($response.timings.predicted_per_second) { $predictedPerSecond = [double]$response.timings.predicted_per_second }
      if ($response.timings.prompt_per_second) { $promptPerSecond = [double]$response.timings.prompt_per_second }
    }
    $formatOk = Test-Format $prompt.name $content
    $useful = ($content.Length -gt 0) -and $formatOk

    Write-Host "Wall time: $wallSec sec"
    Write-Host "finish_reason: $finishReason"
    Write-Host "content character count: $($content.Length)"
    Write-Host "reasoning_content character count: $($reasoningContent.Length)"
    Write-Host "reasoning character count: $($reasoning.Length)"
    Write-Host "total visible+reasoning character count: $totalChars"
    Write-Host "predicted_per_second: $predictedPerSecond"
    Write-Host "prompt_per_second: $promptPerSecond"
    Write-Host "format_ok: $formatOk"
    Write-Host "looks_useful: $useful"
    Write-Host "raw choice keys: $(Get-ObjectKeys $choice)"
    Write-Host "raw message keys: $(Get-ObjectKeys $message)"
    if ($response.usage) { Write-Host "usage: $($response.usage | ConvertTo-Json -Compress -Depth 10)" }
    if ($response.timings) { Write-Host "timings: $($response.timings | ConvertTo-Json -Compress -Depth 10)" }

    if ($content.Length -eq 0 -and $completionTokens -gt 0) {
      Write-Warning "Model generated tokens but returned empty visible content. It may be stuck in thinking or the script may need to read reasoning_content."
    }

    Write-Host "first 300 chars of content:"
    Write-Host (Get-Preview $content)
    if ($content.Length -eq 0) {
      Write-Host "first 300 chars of reasoning_content:"
      Write-Host (Get-Preview $reasoningContent)
    }
  } catch {
    $sw.Stop()
    Write-Warning "Benchmark prompt failed after $([math]::Round($sw.Elapsed.TotalSeconds, 2)) sec: $($_.Exception.Message)"
  }
}