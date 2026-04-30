param(
  [switch]$FixPath
)
$ErrorActionPreference = "Stop"

$npm = Get-Command npm -ErrorAction SilentlyContinue
if (-not $npm) { throw "npm not found. Install Node.js/npm first." }

Write-Host "Installing Pi coding agent with npm..."
npm install -g @mariozechner/pi-coding-agent

$npmBin = Join-Path $env:APPDATA "npm"
if (-not (Get-Command pi -ErrorAction SilentlyContinue) -and (Test-Path $npmBin)) {
  $env:Path += ";$npmBin"
}

if (-not (Get-Command pi -ErrorAction SilentlyContinue)) {
  Write-Host "Pi still not found in this shell."
  Write-Host "Session fix: `$env:Path += `";$npmBin`""
  Write-Host "Permanent user PATH fix:"
  Write-Host "[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path','User') + ';$npmBin', 'User')"
  if ($FixPath) {
    [Environment]::SetEnvironmentVariable("Path", [Environment]::GetEnvironmentVariable("Path", "User") + ";$npmBin", "User")
    Write-Host "Permanent user PATH updated. Open a new terminal."
  }
  exit 1
}

where.exe pi
pi --help
