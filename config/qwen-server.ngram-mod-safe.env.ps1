$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

$env:QWEN_SPEC_TYPE = "ngram-mod"
$env:QWEN_SPEC_NGRAM_N = "8"
$env:QWEN_SPEC_NGRAM_M = "16"
$env:QWEN_DRAFT_MIN = "8"
$env:QWEN_DRAFT_MAX = "16"
