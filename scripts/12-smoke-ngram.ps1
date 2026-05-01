param(
  [Parameter(Position = 0)]
  [ValidateSet("baseline", "ngram-simple", "ngram-mod-safe", "ngram-mod", "agent-highctx-safe", "agent-highctx")]
  [string]$Mode = "baseline",
  [int]$StartupTimeoutSec = 300,
  [int]$DebugTimeoutSec = 60,
  [int]$BenchTimeoutSec = 120,
  [int]$MaxTokens = 96,
  [switch]$KeepServer,
  [switch]$StopExisting
)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$scripts = Join-Path $root "scripts"
$baseUrl = "http://127.0.0.1:8080/v1"
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$runDir = Join-Path $root "runs\smoke\$stamp\$Mode"
New-Item -ItemType Directory -Force -Path $runDir | Out-Null

$serverLog = Join-Path $runDir "server.log"
$waitLog = Join-Path $runDir "wait.log"
$debugLog = Join-Path $runDir "debug.log"
$benchLog = Join-Path $runDir "bench.log"
$resultLog = Join-Path $runDir "result.md"

function Add-Result([string]$Line) {
  Add-Content -Path $resultLog -Value $Line
}

function Join-ErrorLog([string]$LogPath) {
  $errPath = "$LogPath.err"
  if (Test-Path $errPath) {
    Get-Content -Path $errPath | Add-Content -Path $LogPath
  }
}

function Add-ServerTail {
  if (Test-Path $serverLog) {
    Add-Result ""
    Add-Result "## Last 120 lines of server.log"
    Add-Result '```text'
    Get-Content -Path $serverLog -Tail 120 | Add-Content -Path $resultLog
    Add-Result '```'
  }
}

function Invoke-Step([string]$Name, [string]$ScriptPath, [string[]]$ArgsList, [string]$LogPath, [int]$TimeoutSec) {
  Write-Host "Running $Name"
  $errPath = "$LogPath.err"
  $allArgs = @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $ScriptPath) + $ArgsList
  $argString = ConvertTo-ArgumentString $allArgs
  $proc = Start-Process -FilePath "powershell" -ArgumentList $argString -WorkingDirectory $root -RedirectStandardOutput $LogPath -RedirectStandardError $errPath -PassThru -WindowStyle Hidden

  if (-not $proc.WaitForExit($TimeoutSec * 1000)) {
    Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
    Add-Content -Path $LogPath -Value "`n[$Name] timed out after $TimeoutSec sec."
    Join-ErrorLog $LogPath
    return [pscustomobject]@{ ok = $false; exitCode = "timeout"; pid = $proc.Id }
  }

  $proc.Refresh()
  Join-ErrorLog $LogPath
  $exitCode = $proc.ExitCode
  $logText = if (Test-Path $LogPath) { Get-Content -Raw -Path $LogPath } else { "" }
  $logOk = switch ($Name) {
    "wait-endpoint" { $logText -match "Endpoint ready after" }
    "debug" { ($logText -match "finish_reason:\s*stop") -and ($logText -match "content chars:\s*[1-9]") }
    "bench" { ($logText -match "Prompt:\s+simple-coding") -and ($logText -match "finish_reason:\s*stop") }
    default { $false }
  }
  $ok = ($exitCode -eq 0) -or ($null -eq $exitCode -and $logOk)
  return [pscustomobject]@{ ok = $ok; exitCode = $exitCode; pid = $proc.Id; logOk = $logOk }
}

function ConvertTo-ArgumentString([string[]]$ArgsList) {
  $quoted = foreach ($arg in $ArgsList) {
    $s = [string]$arg
    if ($s -match '[\s"]') {
      '"' + ($s -replace '"', '\"') + '"'
    } else {
      $s
    }
  }
  return ($quoted -join " ")
}

function Stop-Qwen {
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $scripts "10-stop-qwen-server.ps1") -Force | Out-Null
}

function Endpoint-Responds {
  try {
    Invoke-RestMethod -Uri "$baseUrl/models" -Method Get -TimeoutSec 2 | Out-Null
    return $true
  } catch {
    return $false
  }
}

$modeScript = switch ($Mode) {
  "baseline" { "02-start-qwen-server.ps1" }
  "ngram-simple" { "02-start-qwen-server-ngram-simple.ps1" }
  "ngram-mod-safe" { "02-start-qwen-server-ngram-mod-safe.ps1" }
  "ngram-mod" { "02-start-qwen-server-ngram-mod.ps1" }
  "agent-highctx-safe" { "02-start-qwen-server-agent-highctx-safe.ps1" }
  "agent-highctx" { "02-start-qwen-server-agent-highctx.ps1" }
}
$serverScript = Join-Path $scripts $modeScript

Set-Content -Path $resultLog -Value "# Smoke result: $Mode`n"
Add-Result "- mode: $Mode"
Add-Result "- start script path: $serverScript"
Add-Result "- baseUrl: $baseUrl"
Add-Result "- startup timeout sec: $StartupTimeoutSec"
Add-Result "- debug request timeout sec: $DebugTimeoutSec"
Add-Result "- bench request timeout sec: $BenchTimeoutSec"
Add-Result "- max tokens: $MaxTokens"
Add-Result "- log paths:"
Add-Result "  - result: $resultLog"
Add-Result "  - server: $serverLog"
Add-Result "  - wait: $waitLog"
Add-Result "  - debug: $debugLog"
Add-Result "  - bench: $benchLog"

if (Endpoint-Responds) {
  Add-Result "- pre-existing endpoint: detected"
  if ($StopExisting) {
    Add-Result "- pre-existing endpoint action: stopping via 10-stop-qwen-server.ps1 -Force"
    Stop-Qwen
  } else {
    Add-Result "- final status: FAIL"
    Add-Result "- exact failure step: pre-existing endpoint on $baseUrl"
    Write-Host "Smoke failed: endpoint already responds on $baseUrl. Re-run with -StopExisting or stop it first."
    exit 1
  }
} else {
  Add-Result "- pre-existing endpoint: none detected"
}

Write-Host "Starting server mode: $Mode"
$serverErrLog = "$serverLog.err"
$serverProc = Start-Process -FilePath "powershell" -ArgumentList @("-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $serverScript) -WorkingDirectory $root -RedirectStandardOutput $serverLog -RedirectStandardError $serverErrLog -PassThru -WindowStyle Hidden
Add-Result "- server process id: $($serverProc.Id)"

$finalStatus = "FAIL"
$failureStep = ""
$waitResult = "not run"
$debugResult = "not run"
$benchResult = "not run"

try {
  $wait = Invoke-Step "wait-endpoint" (Join-Path $scripts "11-wait-endpoint.ps1") @("-BaseUrl", $baseUrl, "-TimeoutSec", [string]$StartupTimeoutSec) $waitLog $StartupTimeoutSec
  $waitResult = "exit=$($wait.exitCode); logOk=$($wait.logOk)"

  if (-not $wait.ok) {
    $serverProc.Refresh()
    Add-Result "- wait result: $waitResult"
    Add-Result "- server process alive after wait failure: $(-not $serverProc.HasExited)"
    if ($serverProc.HasExited) { Add-Result "- server process exit code: $($serverProc.ExitCode)" }
    $failureStep = "wait-endpoint"
    Add-ServerTail
  } else {
    $debug = Invoke-Step "debug" (Join-Path $scripts "09-debug-one-completion.ps1") @("-BaseUrl", $baseUrl, "-Prompt", "Return exactly OK. /no_think", "-MaxTokens", "32", "-RequestTimeoutSec", [string]$DebugTimeoutSec) $debugLog ($DebugTimeoutSec + 10)
    $debugResult = "exit=$($debug.exitCode); logOk=$($debug.logOk)"
    if (-not $debug.ok) {
      $failureStep = "debug"
    } else {
      $bench = Invoke-Step "bench" (Join-Path $scripts "08-benchmark-endpoint.ps1") @("-BaseUrl", $baseUrl, "-NoThink", "-MaxTokens", [string]$MaxTokens, "-RequestTimeoutSec", [string]$BenchTimeoutSec) $benchLog ($BenchTimeoutSec + 10)
      $benchResult = "exit=$($bench.exitCode); logOk=$($bench.logOk)"
      if (-not $bench.ok) {
        $failureStep = "bench"
      } else {
        $finalStatus = "PASS"
      }
    }
  }
} finally {
  Add-Result "- wait result: $waitResult"
  Add-Result "- debug result: $debugResult"
  Add-Result "- bench result: $benchResult"
  Add-Result "- final status: $finalStatus"
  Add-Result "- exact failure step: $failureStep"

  if (-not $KeepServer) {
    Stop-Qwen
    if ($serverProc -and -not $serverProc.HasExited) {
      if (-not $serverProc.WaitForExit(5000)) {
        Stop-Process -Id $serverProc.Id -Force -ErrorAction SilentlyContinue
      }
    }
  } else {
    Add-Result "- server left running by -KeepServer"
  }

  if (Test-Path $serverErrLog) {
    Get-Content -Path $serverErrLog -ErrorAction SilentlyContinue | Add-Content -Path $serverLog -ErrorAction SilentlyContinue
  }
}

if ($finalStatus -eq "PASS") {
  Write-Host "Smoke passed. Logs: $runDir"
  exit 0
}

Write-Host "Smoke failed. Logs: $runDir"
exit 1
