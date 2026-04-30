param(
  [int]$ListenPort = 8081,
  [int]$UpstreamPort = 8080,
  [string]$GrammarPath = ".\grammars\qwen_structured_think.gbnf"
)
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if (-not [System.IO.Path]::IsPathRooted($GrammarPath)) {
  $GrammarPath = Join-Path $root $GrammarPath
}
$GrammarPath = [System.IO.Path]::GetFullPath($GrammarPath)
$proxy = Join-Path $root "scripts\gbnf_proxy.py"

if (-not (Test-Path $GrammarPath)) { throw "Grammar file not found: $GrammarPath" }
if (-not (Test-Path $proxy)) { throw "Proxy script not found: $proxy" }

Write-Host "Starting experimental GBNF proxy"
Write-Host "Listen URL: http://127.0.0.1:$ListenPort"
Write-Host "Upstream URL: http://127.0.0.1:$UpstreamPort"
Write-Host "Grammar file: $GrammarPath"
Write-Host "Point Pi provider baseUrl at http://127.0.0.1:$ListenPort/v1"

python $proxy --listen-port $ListenPort --upstream "http://127.0.0.1:$UpstreamPort" --grammar $GrammarPath
