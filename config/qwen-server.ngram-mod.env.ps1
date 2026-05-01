$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

$env:QWEN_SPEC_TYPE = "ngram-mod"

# Conservative profile. The previous 24/48/48/64 profile hung on this setup.
# Larger profiles can be tried manually later, but start here.
# If this still hangs, use ngram-simple or baseline.
$env:QWEN_SPEC_NGRAM_N = "16"
$env:QWEN_SPEC_NGRAM_M = "32"
$env:QWEN_DRAFT_MIN = "16"
$env:QWEN_DRAFT_MAX = "32"

# Aggressive profile, disabled by default:
# $env:QWEN_SPEC_NGRAM_N = "24"
# $env:QWEN_SPEC_NGRAM_M = "48"
# $env:QWEN_DRAFT_MIN = "48"
# $env:QWEN_DRAFT_MAX = "64"
