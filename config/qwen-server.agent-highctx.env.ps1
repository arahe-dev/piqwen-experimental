$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

# Risky high-context experiment.
# 104858 is about 80% of 131072.
# 4096 batch/ubatch is experimental and may OOM on 8 GB VRAM.
# Normal piqwen agent remains the sane default for tool-calling.
$env:QWEN_SKIP_CHAT_PARSING = "false"
$env:QWEN_SPEC_TYPE = "none"
$env:QWEN_REASONING = "on"
$env:QWEN_REASONING_FORMAT = "none"
$env:QWEN_CHAT_TEMPLATE_KWARGS = '{"enable_thinking":true,"preserve_thinking":true}'
$env:QWEN_CTX = "104858"
$env:QWEN_N_PREDICT = "8192"
$env:QWEN_BATCH_SIZE = "4096"
$env:QWEN_UBATCH_SIZE = "4096"
$env:QWEN_NO_CONTEXT_SHIFT = "true"
