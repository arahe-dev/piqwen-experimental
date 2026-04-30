param(
  [string]$BaseUrl = "http://127.0.0.1:8080/v1",
  [string]$Model = "qwen3.6-35b-a3b-local"
)
$ErrorActionPreference = "Stop"

$prompts = @(
  @{ name = "simple-coding"; text = "Write a small Python function add(a, b) with one example call." },
  @{ name = "schema-repeated-output"; text = "Return JSON lines for 12 fake test cases with fields name, input, expected. Keep schema identical." },
  @{ name = "repo-audit-style"; text = "Briefly audit this imaginary repo layout: src/app.py, tests/test_app.py, README.md. List likely risks and one first patch." }
)

$uri = $BaseUrl.TrimEnd("/") + "/chat/completions"
Write-Host "Endpoint URL: $BaseUrl"
Write-Host "Model: $Model"

foreach ($prompt in $prompts) {
  $body = @{
    model = $Model
    messages = @(@{ role = "user"; content = $prompt.text })
    temperature = 0.2
    max_tokens = 512
    stream = $false
  } | ConvertTo-Json -Depth 10

  Write-Host ""
  Write-Host "Prompt: $($prompt.name)"
  $sw = [System.Diagnostics.Stopwatch]::StartNew()
  try {
    $response = Invoke-RestMethod -Uri $uri -Method Post -ContentType "application/json" -Body $body
    $sw.Stop()
    $text = $response.choices[0].message.content
    $preview = if ($text.Length -gt 300) { $text.Substring(0, 300) } else { $text }
    Write-Host "Wall time: $([math]::Round($sw.Elapsed.TotalSeconds, 2)) sec"
    Write-Host "Response characters: $($text.Length)"
    if ($response.usage) { Write-Host "Usage: $($response.usage | ConvertTo-Json -Compress)" }
    if ($response.timings) { Write-Host "Timings: $($response.timings | ConvertTo-Json -Compress)" }
    Write-Host "First 300 chars:"
    Write-Host $preview
  } catch {
    $sw.Stop()
    Write-Warning "Benchmark prompt failed after $([math]::Round($sw.Elapsed.TotalSeconds, 2)) sec: $($_.Exception.Message)"
  }
}
