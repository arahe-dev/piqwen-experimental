function Set-EnvDefault([string]$Name, [string]$Value) {
  if ([string]::IsNullOrWhiteSpace([string](Get-Item -Path "Env:$Name" -ErrorAction SilentlyContinue).Value)) {
    Set-Item -Path "Env:$Name" -Value $Value
  }
}

# Path to your llama.cpp server executable.
Set-EnvDefault "LLAMA_SERVER_EXE" "C:\Users\arahe\dev\llama.cpp\build\bin\Release\llama-server.exe"

# Path to the Qwen GGUF file. Change this when you move the model.
Set-EnvDefault "QWEN_GGUF" "C:\bread_v2\gguf\Qwen3.6-35B-A3B-UD-Q4_K_M.gguf"

# Localhost bind only. Do not use 0.0.0.0 for this setup.
Set-EnvDefault "QWEN_HOST" "127.0.0.1"

# Port used by llama-server and Pi.
Set-EnvDefault "QWEN_PORT" "8080"

# Context window. 32768 is useful with 48 GB RAM, but lower it if memory pressure is high.
Set-EnvDefault "QWEN_CTX" "32768"

# Max generated tokens for server-side defaults.
Set-EnvDefault "QWEN_N_PREDICT" "8192"

# Optional batch tuning. Leave empty for llama.cpp defaults.
Set-EnvDefault "QWEN_BATCH_SIZE" ""
Set-EnvDefault "QWEN_UBATCH_SIZE" ""

# Experimental long-context mode. Leave false for normal daily use.
Set-EnvDefault "QWEN_NO_CONTEXT_SHIFT" "false"

# Model ID shown to Pi and OpenAI-compatible clients.
Set-EnvDefault "QWEN_MODEL_ALIAS" "qwen3.6-35b-a3b-local"

# Server chat/reasoning mode.
# QWEN_SKIP_CHAT_PARSING=true is the current benchmark/direct-chat behavior.
# Agent modes should set QWEN_SKIP_CHAT_PARSING=false so llama.cpp can parse chat/tool-call structures.
Set-EnvDefault "QWEN_SKIP_CHAT_PARSING" "true"

# Controls llama-server --reasoning when the flag is supported.
Set-EnvDefault "QWEN_REASONING" "off"

# Controls llama-server --reasoning-format when the flag is supported.
Set-EnvDefault "QWEN_REASONING_FORMAT" "none"

# Controls llama.cpp --chat-template-kwargs when supported.
# Windows JSON quoting may need escaped quotes, for example:
# "{\"enable_thinking\":false}"
Set-EnvDefault "QWEN_CHAT_TEMPLATE_KWARGS" ""

# Optional llama.cpp speculative decoding mode.
# Allowed values:
# - none: baseline, no speculation.
# - ngram-simple: draftless/pattern-based speculation with lower risk.
# - ngram-mod: experimental llama.cpp ngram mode often shown for reasoning models.
#
# ngram-mod may help repetitive coding output, schemas, markdown, and repeated edits.
# It can also be slower or freeze on some llama.cpp builds/tasks, so benchmark it
# against baseline before using it for real work.
Set-EnvDefault "QWEN_SPEC_TYPE" "none"
Set-EnvDefault "QWEN_SPEC_NGRAM_N" "24"
Set-EnvDefault "QWEN_SPEC_NGRAM_M" "48"
Set-EnvDefault "QWEN_DRAFT_MIN" "48"
Set-EnvDefault "QWEN_DRAFT_MAX" "64"
