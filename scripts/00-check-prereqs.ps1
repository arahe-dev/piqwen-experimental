param()
$ErrorActionPreference = "Continue"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$config = Join-Path $root "config\qwen-server.example.env.ps1"
if (Test-Path $config) { . $config }

function Check-Cmd([string]$Name) {
  $cmd = Get-Command $Name -ErrorAction SilentlyContinue
  if ($cmd) {
    Write-Host "[ok] $Name -> $($cmd.Source)"
    return $true
  }
  Write-Host "[missing] $Name"
  return $false
}

Write-Host "Checking local Pi + Qwen prerequisites..."
$nodeOk = Check-Cmd node
$npmOk = Check-Cmd npm
$piOk = Check-Cmd pi

if (-not $piOk) {
  $npmBin = Join-Path $env:APPDATA "npm"
  if (Test-Path $npmBin) {
    Write-Host "[hint] Pi may be installed but not in this session PATH."
    Write-Host "       Run: `$env:Path += `";$npmBin`""
  } else {
    Write-Host "[hint] Install Pi with: npm install -g @mariozechner/pi-coding-agent"
  }
}

$fallbackServer = "C:\Users\arahe\dev\llama.cpp\build\bin\Release\llama-server.exe"
$serverPath = $env:LLAMA_SERVER_EXE
if ($serverPath -and (Test-Path $serverPath)) {
  Write-Host "[ok] LLAMA_SERVER_EXE -> $serverPath"
} elseif (Test-Path $fallbackServer) {
  Write-Host "[ok] fallback llama-server -> $fallbackServer"
  Write-Host "[hint] Set `$env:LLAMA_SERVER_EXE = `"$fallbackServer`""
} else {
  Write-Host "[missing] llama-server.exe"
  Write-Host "          Edit config\qwen-server.example.env.ps1 with your llama-server path."
}

if ($env:QWEN_GGUF) {
  if (Test-Path $env:QWEN_GGUF) {
    Write-Host "[ok] QWEN_GGUF -> $env:QWEN_GGUF"
  } else {
    Write-Host "[missing] QWEN_GGUF -> $env:QWEN_GGUF"
    Write-Host "          Edit config\qwen-server.example.env.ps1 with your GGUF path."
  }
} else {
  Write-Host "[hint] QWEN_GGUF is not set yet."
}

if (-not $nodeOk -or -not $npmOk) {
  Write-Host "[next] Install Node.js/npm before installing Pi."
} elseif (-not $piOk) {
  Write-Host "[next] Run scripts\01-install-pi.ps1"
} else {
  Write-Host "[next] Edit config, then run scripts\02-start-qwen-server.ps1"
}
