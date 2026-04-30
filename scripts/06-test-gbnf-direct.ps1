param()
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

$hostName = if ($env:QWEN_HOST) { $env:QWEN_HOST } else { "127.0.0.1" }
$port = if ($env:QWEN_PORT) { $env:QWEN_PORT } else { "8080" }
$model = if ($env:QWEN_MODEL_ALIAS) { $env:QWEN_MODEL_ALIAS } else { "qwen3.6-35b-a3b-local" }
$grammarPath = Join-Path $root "grammars\qwen_structured_think.gbnf"

if (-not (Test-Path $grammarPath)) { throw "Grammar not found: $grammarPath" }
$grammar = Get-Content -Raw -Path $grammarPath

function Show-Result([string]$Endpoint, $Response, [string]$Text) {
  Write-Host "Endpoint tried: $Endpoint"
  Write-Host "HTTP status: $($Response.StatusCode)"
  Write-Host "Returned text:"
  Write-Host $Text
  $ok = $Text -match "^\s*<think>\s*\nGOAL:"
  Write-Host "Starts with structured think header: $ok"
}

function Post-Json([string]$Uri, [object]$Body) {
  $json = $Body | ConvertTo-Json -Depth 10
  Invoke-WebRequest -UseBasicParsing -Uri $Uri -Method Post -ContentType "application/json" -Body $json
}

$chatUri = "http://${hostName}:${port}/v1/chat/completions"
$completionUri = "http://${hostName}:${port}/completion"

try {
  $body = @{
    model = $model
    messages = @(@{ role = "user"; content = "Write a Python function that adds two integers. Keep it short." })
    temperature = 0.2
    max_tokens = 512
    stream = $false
    grammar = $grammar
  }
  $response = Post-Json $chatUri $body
  $parsed = $response.Content | ConvertFrom-Json
  $text = $parsed.choices[0].message.content
  Show-Result $chatUri $response $text
  exit 0
} catch {
  Write-Warning "Chat completions grammar test failed: $($_.Exception.Message)"
}

try {
  $body = @{
    prompt = "Write a Python function that adds two integers. Keep it short."
    n_predict = 512
    temperature = 0.2
    grammar = $grammar
  }
  $response = Post-Json $completionUri $body
  $parsed = $response.Content | ConvertFrom-Json
  $text = if ($parsed.content) { $parsed.content } elseif ($parsed.choices) { $parsed.choices[0].text } else { $response.Content }
  Show-Result $completionUri $response $text
  exit 0
} catch {
  Write-Warning "Completion grammar test failed: $($_.Exception.Message)"
}

Write-Host "This llama.cpp build/API path may not support GBNF through this endpoint. Use proxy mode or llama-cli grammar-file mode."
exit 1
