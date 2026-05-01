param(
  [string]$BaseUrl = "http://127.0.0.1:8080/v1",
  [int]$TimeoutSec = 120,
  [int]$IntervalSec = 2
)
$ErrorActionPreference = "Continue"

$modelsUrl = $BaseUrl.TrimEnd("/") + "/models"
$sw = [System.Diagnostics.Stopwatch]::StartNew()
Write-Host "Waiting for endpoint: $modelsUrl"

while ($sw.Elapsed.TotalSeconds -lt $TimeoutSec) {
  try {
    Invoke-RestMethod -Uri $modelsUrl -Method Get -TimeoutSec $IntervalSec | Out-Null
    Write-Host "Endpoint ready after $([math]::Round($sw.Elapsed.TotalSeconds, 1)) sec"
    exit 0
  } catch {
    Write-Host "Not ready after $([math]::Round($sw.Elapsed.TotalSeconds, 1)) sec"
    Start-Sleep -Seconds $IntervalSec
  }
}

Write-Host "Timed out after $TimeoutSec sec waiting for endpoint."
exit 1
