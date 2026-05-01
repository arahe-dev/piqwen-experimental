param()
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

$hostName = if ($env:QWEN_HOST) { $env:QWEN_HOST } else { "127.0.0.1" }
$port = if ($env:QWEN_PORT) { $env:QWEN_PORT } else { "8080" }
$model = if ($env:QWEN_MODEL_ALIAS) { $env:QWEN_MODEL_ALIAS } else { "qwen3.6-35b-a3b-local" }

function Get-StringField($Object, [string]$Name) {
  if ($null -eq $Object) { return "" }
  $prop = $Object.PSObject.Properties[$Name]
  if ($null -eq $prop -or $null -eq $prop.Value) { return "" }
  return [string]$prop.Value
}

function Post-Json([string]$Uri, [object]$Body) {
  $json = $Body | ConvertTo-Json -Depth 20
  Invoke-WebRequest -UseBasicParsing -Uri $Uri -Method Post -ContentType "application/json" -Body $json
}

function Test-Grammar([string]$Name, [string]$GrammarPath, [string]$Prompt, [scriptblock]$Obeyed) {
  if (-not (Test-Path $GrammarPath)) { throw "Grammar not found: $GrammarPath" }
  $grammar = Get-Content -Raw -Path $GrammarPath
  $chatUri = "http://${hostName}:${port}/v1/chat/completions"

  Write-Host ""
  Write-Host "Testing grammar: $Name"
  Write-Host "Grammar path: $GrammarPath"

  try {
    $body = @{
      model = $model
      messages = @(@{ role = "user"; content = $Prompt })
      temperature = 0.0
      max_tokens = 192
      stream = $false
      grammar = $grammar
    }
    $response = Post-Json $chatUri $body
    $parsed = $response.Content | ConvertFrom-Json
    $choice = $parsed.choices[0]
    $message = $choice.message
    $content = Get-StringField $message "content"
    $reasoningContent = Get-StringField $message "reasoning_content"
    $finishReason = Get-StringField $choice "finish_reason"
    $ok = & $Obeyed $content $reasoningContent

    Write-Host "endpoint tried: $chatUri"
    Write-Host "HTTP status: $($response.StatusCode)"
    Write-Host "finish_reason: $finishReason"
    Write-Host "content:"
    Write-Host $content
    Write-Host "reasoning_content:"
    Write-Host $reasoningContent
    Write-Host "grammar appeared obeyed: $ok"
    return [bool]$ok
  } catch {
    Write-Warning "$Name grammar test failed: $($_.Exception.Message)"
    return $false
  }
}

$jsonGrammar = Join-Path $root "grammars\json_ok.gbnf"
$thinkGrammar = Join-Path $root "grammars\qwen_structured_think.gbnf"

$jsonOk = Test-Grammar `
  -Name "json_ok" `
  -GrammarPath $jsonGrammar `
  -Prompt 'Return exactly {"ok":"yes"} and nothing else.' `
  -Obeyed { param($content, $reasoningContent) ($content.Trim() -eq '{"ok":"yes"}') }

if (-not $jsonOk) {
  Write-Host "Direct GBNF is not working on this llama-server endpoint/build. Do not trust structured-think GBNF yet."
  exit 1
}

$thinkOk = Test-Grammar `
  -Name "qwen_structured_think" `
  -GrammarPath $thinkGrammar `
  -Prompt "Write a Python function that adds two integers. Keep it short. /no_think" `
  -Obeyed { param($content, $reasoningContent) ($content -match "^\s*<think>\s*\nGOAL:") }

if (-not $thinkOk) {
  Write-Host "JSON GBNF worked, but structured-think GBNF did not appear obeyed. Use simple grammars or structured prompt templates first."
  exit 1
}

exit 0
