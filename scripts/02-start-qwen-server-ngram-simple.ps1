$ErrorActionPreference = "Stop"

$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
. (Join-Path $root "config\qwen-server.ngram-simple.env.ps1")
& (Join-Path $root "scripts\02-start-qwen-server.ps1")
