# Path to your llama.cpp server executable.
$env:LLAMA_SERVER_EXE = "C:\Users\arahe\dev\llama.cpp\build\bin\Release\llama-server.exe"

# Path to the Qwen GGUF file. Change this when you move the model.
$env:QWEN_GGUF = "C:\bread_v2\gguf\Qwen3.6-35B-A3B-UD-Q4_K_M.gguf"

# Localhost bind only. Do not use 0.0.0.0 for this setup.
$env:QWEN_HOST = "127.0.0.1"

# Port used by llama-server and Pi.
$env:QWEN_PORT = "8080"

# Context window. 32768 is useful with 48 GB RAM, but lower it if memory pressure is high.
$env:QWEN_CTX = "32768"

# Max generated tokens for server-side defaults.
$env:QWEN_N_PREDICT = "8192"

# Model ID shown to Pi and OpenAI-compatible clients.
$env:QWEN_MODEL_ALIAS = "qwen3.6-35b-a3b-local"

# Optional llama.cpp speculative decoding mode.
# Allowed values:
# - none: baseline, no speculation.
# - ngram-simple: draftless/pattern-based speculation with lower risk.
# - ngram-mod: experimental llama.cpp ngram mode often shown for reasoning models.
#
# ngram-mod may help repetitive coding output, schemas, markdown, and repeated edits.
# It can also be slower or freeze on some llama.cpp builds/tasks, so benchmark it
# against baseline before using it for real work.
$env:QWEN_SPEC_TYPE = "none"
$env:QWEN_SPEC_NGRAM_N = "24"
$env:QWEN_SPEC_NGRAM_M = "48"
$env:QWEN_DRAFT_MIN = "48"
$env:QWEN_DRAFT_MAX = "64"
