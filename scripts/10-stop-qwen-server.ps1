param(
  [switch]$Force
)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

$model = [string]$env:QWEN_GGUF
$port = if ($env:QWEN_PORT) { [string]$env:QWEN_PORT } else { "8080" }

$processes = Get-CimInstance Win32_Process | Where-Object {
  $cmd = [string]$_.CommandLine
  $name = [string]$_.Name
  if ($name -notmatch "llama-server") { return $false }
  if ($cmd -and $model -and $cmd.Contains($model)) { return $true }
  if ($cmd -and $cmd -match "(--port\s+$port|--port=$port|-p\s+$port)") { return $true }
  return $false
}

if (-not $processes) {
  Write-Host "No likely piqwen llama-server processes found."
  exit 0
}

Write-Host "Candidate llama-server processes:"
$processes | ForEach-Object {
  Write-Host "PID=$($_.ProcessId) Name=$($_.Name)"
  Write-Host "CommandLine=$($_.CommandLine)"
}

if (-not $Force) {
  $answer = Read-Host "Stop these processes? Type YES to continue"
  if ($answer -ne "YES") {
    Write-Host "No processes stopped."
    exit 1
  }
}

foreach ($proc in $processes) {
  try {
    Stop-Process -Id $proc.ProcessId -Force -ErrorAction Stop
    Write-Host "Stopped PID $($proc.ProcessId)"
  } catch {
    Write-Warning "Failed to stop PID $($proc.ProcessId): $($_.Exception.Message)"
  }
}
