param()
$ErrorActionPreference = "Continue"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

$hostName = if ($env:QWEN_HOST) { $env:QWEN_HOST } else { "127.0.0.1" }
$port = if ($env:QWEN_PORT) { $env:QWEN_PORT } else { "8080" }
$alias = if ($env:QWEN_MODEL_ALIAS) { $env:QWEN_MODEL_ALIAS } else { "qwen3.6-35b-a3b-local" }
$base = "http://${hostName}:${port}/v1"

Write-Host "Testing $base/models"
try {
  $models = Invoke-RestMethod -Uri "$base/models" -Method Get
  Write-Host "[ok] /v1/models works"
  $ids = @($models.data | ForEach-Object { $_.id })
  Write-Host "Detected model IDs: $($ids -join ', ')"
  if ($ids -notcontains $alias) {
    Write-Host "[warn] Expected alias '$alias' not found. Pi model ID may need adjustment."
  }
} catch {
  Write-Host "[fail] /v1/models failed: $($_.Exception.Message)"
}

Write-Host "Testing $base/chat/completions"
$body = @{
  model = $alias
  messages = @(@{ role = "user"; content = "Reply with exactly: local-qwen-ok" })
  temperature = 0
  max_tokens = 16
} | ConvertTo-Json -Depth 8

try {
  $resp = Invoke-RestMethod -Uri "$base/chat/completions" -Method Post -ContentType "application/json" -Body $body
  $text = $resp.choices[0].message.content
  Write-Host "[ok] chat completion works"
  Write-Host "Returned text: $text"
} catch {
  Write-Host "[fail] chat completion failed: $($_.Exception.Message)"
}
