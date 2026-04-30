$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

$env:QWEN_SPEC_TYPE = "ngram-simple"
$env:QWEN_DRAFT_MAX = "32"
