# ngram speculative decoding

# Pi agent/tool-calling modes

Benchmark mode:

```powershell
piqwen start
```

Uses the fast direct-chat profile: reasoning off, reasoning format none, and chat parsing may be skipped.

Agent mode:

```powershell
piqwen agent
```

Uses chat parsing, disables ngram, enables reasoning, and passes Qwen thinking kwargs when supported. This is experimental and only tests whether the local Qwen + llama.cpp + Pi provider path can produce executable tool calls.

Agent no-think fallback:

```powershell
piqwen agent-nothink
```

Uses chat parsing, disables ngram, and disables thinking. Try this if `piqwen agent` prints raw `<tool_call>` blocks.

If both agent modes print raw tool-call markup, the likely issue is provider/tool-call parsing or chat-template mismatch, not benchmark speed.

## What it is

llama.cpp ngram speculative decoding is draftless, pattern-based speculation in `llama-server`. It does not require a second draft model.

## Why it might help piqwen

Coding-agent output often repeats structures: function bodies, markdown sections, JSON keys, tests, imports, and patch summaries. Ngram speculation may accelerate those repeated spans.

## Why it might not help Qwen3.6-35B-A3B

Qwen3.6-35B-A3B community results are mixed. Some coding-like prompts may speed up, while some hardware/build combinations show no net gain.

## Known risks

- Slowdown.
- Freezes on some llama.cpp builds/tasks.
- No speedup despite extra flags.
- Quality should still be checked because speed is not the only metric.

## ngram hang safety

`ngram-mod` has hung on this machine. Treat baseline as the trusted fallback and treat every ngram mode as experimental.

Recommended order:

```powershell
piqwen smoke baseline
piqwen smoke ngram-simple
piqwen smoke ngram-mod-safe
piqwen smoke ngram-mod
```

`ngram-simple` is safer than `ngram-mod`. `ngram-mod-safe` is the first ngram-mod profile to try. The default `ngram-mod` profile is now conservative, but it can still hang.

If `ngram-mod-safe` hangs, abandon `ngram-mod` for this build/hardware and use baseline or `ngram-simple`.

Cleanup command:

```powershell
piqwen stop -Force
```

Only run full benchmark comparisons after smoke passes. Require visible content, sane `finish_reason`, no hangs, and wall-time improvement. Do not judge by TPS alone.

## How to run baseline

```powershell
.\scripts\02-start-qwen-server.ps1
```

## How to run ngram-simple

```powershell
.\scripts\02-start-qwen-server-ngram-simple.ps1
```

## How to run ngram-mod

```powershell
.\scripts\02-start-qwen-server-ngram-mod.ps1
```

## How to run ngram-mod-safe

```powershell
.\scripts\02-start-qwen-server-ngram-mod-safe.ps1
```

## What metrics to collect

- Wall time per prompt.
- Content character count.
- Reasoning character count.
- Completion tokens.
- Whether the server freezes.
- Response quality.
- Format adherence.
- First-token latency if visible.
- Total accepted task time, not just tokens per second.

## Empty content during benchmarks

Empty visible `content` with nonzero `completion_tokens` usually means Qwen spent the whole budget in thinking, or the client needs to read `reasoning_content` / `reasoning`.

Use:

```powershell
.\scripts\08-benchmark-endpoint.ps1 -NoThink -MaxTokens 192
.\scripts\09-debug-one-completion.ps1
```

Do not compare ngram modes until content and reasoning extraction is fixed.

# GBNF structured thinking

## What GBNF is

GBNF is llama.cpp grammar-constrained decoding. It can force the model output into a narrow shape.

## Why structured think slots may reduce overthinking

Short fixed slots such as `GOAL`, `FILES`, `CHANGE`, and `EDGE` force the model to spend planning budget in predictable places before producing the real answer.

## Why Pi likely needs direct endpoint support or a proxy

Pi can point at OpenAI-compatible providers, but it may not inject llama.cpp-specific request fields such as `grammar`. A proxy can add the field before forwarding to llama-server.

## How to test direct GBNF

```powershell
.\scripts\06-test-gbnf-direct.ps1
```

This tests `grammars\json_ok.gbnf` first. Do not trust structured-thinking GBNF until the tiny JSON grammar works.

## How to start the GBNF proxy

```powershell
.\scripts\07-start-gbnf-proxy.ps1
```

## How to point Pi at the proxy config

```powershell
.\scripts\04-write-pi-config.ps1 -Mode gbnf-proxy
```

Then run Pi and select the local GBNF model.

## Caveats

- The proxy forces non-streaming responses.
- Some llama.cpp builds may ignore or reject grammar on chat completions.
- Some chat templates or Jinja behavior may conflict with a strict grammar.
- If Pi behaves badly through the proxy, return to baseline config.
- If direct GBNF fails, try proxy mode.
- If proxy mode also fails, leave GBNF disabled and use structured prompt templates only.

# Recommended benchmark matrix

| Mode | Server | Pi baseUrl | Prompt template | What to measure |
| --- | --- | --- | --- | --- |
| baseline | 8080 | 8080 | normal | wall time/quality |
| ngram-simple | 8080 | 8080 | normal | speed vs baseline |
| ngram-mod-safe | 8080 | 8080 | normal | hang safety/speed vs baseline |
| ngram-mod | 8080 | 8080 | normal | speed vs baseline/freezes |
| baseline + structured prompt | 8080 | 8080 | structured | format adherence/quality |
| gbnf proxy | 8080+8081 | 8081 | structured | enforced format/latency |
| ngram-mod + gbnf proxy | 8080+8081 | 8081 | structured | speed+format |
