$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

# Experimental Pi tool-calling fallback.
# Reasoning is off in case thinking interferes with tool parsing.
# This still leaves chat parsing enabled by not using --skip-chat-parsing.
$env:QWEN_SKIP_CHAT_PARSING = "false"
$env:QWEN_SPEC_TYPE = "none"
$env:QWEN_REASONING = "off"
$env:QWEN_REASONING_FORMAT = "none"
$env:QWEN_CHAT_TEMPLATE_KWARGS = '{"enable_thinking":false}'
