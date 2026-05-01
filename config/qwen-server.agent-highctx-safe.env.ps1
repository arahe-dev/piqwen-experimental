$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

# First high-context experiment. Test this before the larger highctx profile.
$env:QWEN_SKIP_CHAT_PARSING = "false"
$env:QWEN_SPEC_TYPE = "none"
$env:QWEN_REASONING = "on"
$env:QWEN_REASONING_FORMAT = "none"
$env:QWEN_CHAT_TEMPLATE_KWARGS = '{"enable_thinking":true,"preserve_thinking":true}'
$env:QWEN_CTX = "65536"
$env:QWEN_N_PREDICT = "8192"
$env:QWEN_BATCH_SIZE = "2048"
$env:QWEN_UBATCH_SIZE = "512"
$env:QWEN_NO_CONTEXT_SHIFT = "true"
