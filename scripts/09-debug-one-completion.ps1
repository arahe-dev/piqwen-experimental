param(
  [string]$BaseUrl = "http://127.0.0.1:8080/v1",
  [string]$Model = "qwen3.6-35b-a3b-local",
  [string]$Prompt = "Say hello directly. /no_think",
  [int]$MaxTokens = 128,
  [int]$RequestTimeoutSec = 60,
  [string]$GrammarPath = ""
)
$ErrorActionPreference = "Stop"

$uri = $BaseUrl.TrimEnd("/") + "/chat/completions"
$body = @{
  model = $Model
  messages = @(@{ role = "user"; content = $Prompt })
  temperature = 0.2
  max_tokens = $MaxTokens
  stream = $false
}

if ($GrammarPath) {
  if (-not (Test-Path $GrammarPath)) { throw "Grammar file not found: $GrammarPath" }
  $body.grammar = Get-Content -Raw -Path $GrammarPath
}

$json = $body | ConvertTo-Json -Depth 20
$response = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json" -Body $json -TimeoutSec $RequestTimeoutSec

Write-Host "Full JSON response:"
Write-Host ($response | ConvertTo-Json -Depth 50)

$choice = $response.choices[0]
$message = $choice.message
$content = if ($message.PSObject.Properties["content"] -and $null -ne $message.content) { [string]$message.content } else { "" }
$reasoningContent = if ($message.PSObject.Properties["reasoning_content"] -and $null -ne $message.reasoning_content) { [string]$message.reasoning_content } else { "" }
$reasoning = if ($message.PSObject.Properties["reasoning"] -and $null -ne $message.reasoning) { [string]$message.reasoning } else { "" }

Write-Host ""
Write-Host "Extracted fields:"
Write-Host "finish_reason: $($choice.finish_reason)"
Write-Host "content chars: $($content.Length)"
Write-Host "reasoning_content chars: $($reasoningContent.Length)"
Write-Host "reasoning chars: $($reasoning.Length)"
Write-Host "content:"
Write-Host $content
Write-Host "reasoning_content:"
Write-Host $reasoningContent
Write-Host "reasoning:"
Write-Host $reasoning
