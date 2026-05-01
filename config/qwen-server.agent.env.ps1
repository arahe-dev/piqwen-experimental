$configDir = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $configDir "qwen-server.example.env.ps1")

# Experimental Pi repo-audit/tool-calling mode.
# Reasoning is on for planning and repo comprehension.
# If raw <tool_call> blocks still appear in Pi, try agent-nothink.
# If this llama.cpp build rejects this JSON quoting, adjust only this env file.
$env:QWEN_SKIP_CHAT_PARSING = "false"
$env:QWEN_SPEC_TYPE = "none"
$env:QWEN_REASONING = "on"
$env:QWEN_REASONING_FORMAT = "none"
$env:QWEN_CHAT_TEMPLATE_KWARGS = '{"enable_thinking":true,"preserve_thinking":true}'
