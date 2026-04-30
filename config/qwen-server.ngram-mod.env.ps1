$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

$env:QWEN_SPEC_TYPE = "ngram-mod"
$env:QWEN_SPEC_NGRAM_N = "24"
$env:QWEN_SPEC_NGRAM_M = "48"
$env:QWEN_DRAFT_MIN = "48"
$env:QWEN_DRAFT_MAX = "64"
