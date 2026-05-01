# Pi + Local Qwen Setup

This is a practical Windows setup for running Pi against a local Qwen3.6-35B-A3B Q4_K_M GGUF through `llama.cpp` `llama-server`.

It is tuned for an 8 GB VRAM / 48 GB RAM machine. Expect practical coding-agent usage around the low 30 TPS range when the server is configured well. Lower context if the machine starts swapping or the server becomes unresponsive.

## Quickstart

1. Edit `config\qwen-server.example.env.ps1`.
   Set `LLAMA_SERVER_EXE`, `QWEN_GGUF`, port, context, and model alias. You can also dot-source it in your shell:

   ```powershell
   . C:\Users\arahe\piqwen\config\qwen-server.example.env.ps1
   ```

2. Check prerequisites:

   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\00-check-prereqs.ps1
   ```

3. Install Pi:

   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\01-install-pi.ps1
   ```

4. Start Qwen server:

   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\02-start-qwen-server.ps1
   ```

5. In a second terminal, test the endpoint:

   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\03-test-qwen-endpoint.ps1
   ```

6. Write Pi local model config and compaction settings:

   ```powershell
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\04-write-pi-config.ps1
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\06-write-pi-settings.ps1
   ```

7. `cd` into a real repo and run Pi:

   ```powershell
   cd C:\path\to\repo
   powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\05-run-pi-here.ps1
   ```

The shorter wrapper commands are:

```powershell
piqwen check
piqwen start
piqwen test
piqwen config
piqwen settings
piqwen run
```

`piqwen settings` enables Pi auto-compaction with a trigger around 25k tokens for the 32k local Qwen context. `piqwen run` also reapplies this setting before launching Pi.

## Agent mode vs benchmark mode

`piqwen start` is the recommended benchmark/direct-chat mode. It is fast, keeps reasoning off, and may use `--skip-chat-parsing`.

`piqwen agent` is the experimental Pi repo-audit/tool-calling mode. It turns reasoning on, keeps chat parsing enabled by not using `--skip-chat-parsing`, disables ngram, and passes Qwen chat-template kwargs when supported.

`piqwen agent-nothink` is the fallback Pi tool-calling mode. It keeps chat parsing enabled, disables ngram, and turns reasoning/thinking off.

Agent mode is designed to test whether Pi can execute tools through local Qwen. It may still print raw `<tool_call>` markup if Pi or llama.cpp cannot parse this Qwen tool-call format. If `agent` fails but `agent-nothink` works, reasoning is probably interfering with tool parsing. If both fail, likely causes are Pi provider config, llama.cpp Qwen tool-call parser support, or chat-template mismatch.

Benchmark mode should remain the default for speed tests.

Tool-call test:

Terminal 1:

```powershell
cd C:\Users\arahe\piqwen
piqwen stop -Force
piqwen agent
```

Terminal 2:

```powershell
cd C:\ivy
pi
```

Inside Pi:

```text
Use the bash tool to run exactly this command and then stop:

pwd
```

Pass: Pi executes bash and returns the working directory.

Fail: Pi prints raw `<tool_call>` XML.

Fallback:

```powershell
cd C:\Users\arahe\piqwen
piqwen stop -Force
piqwen agent-nothink
```

## Experimental modes

These are opt-in. Do not assume a speedup. Benchmark quality and wall time, not only TPS.

Baseline:

```powershell
.\scripts\02-start-qwen-server.ps1
```

ngram-simple:

```powershell
.\scripts\02-start-qwen-server-ngram-simple.ps1
```

ngram-mod:

```powershell
.\scripts\02-start-qwen-server-ngram-mod.ps1
```

ngram-mod-safe:

```powershell
.\scripts\02-start-qwen-server-ngram-mod-safe.ps1
```

If `ngram-mod` freezes or slows down, stop it and return to baseline.

ngram hang safety:

`ngram-mod` has hung on this machine. Baseline is the trusted fallback. `ngram-simple` is safer than `ngram-mod`, and `ngram-mod-safe` is the first ngram-mod profile to try. The default `ngram-mod` profile is now conservative, but it is still experimental.

Use smoke tests before real benchmarks:

```powershell
piqwen smoke baseline
piqwen smoke ngram-simple
piqwen smoke ngram-mod-safe
piqwen smoke ngram-mod
```

To inspect the latest baseline smoke logs:

```powershell
$baseline = Get-ChildItem .\runs\smoke -Directory -Recurse |
  Where-Object { $_.Name -eq "baseline" } |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 1
```

If `ngram-mod-safe` hangs, abandon `ngram-mod` for this llama.cpp build/hardware combination. Clean up with:

```powershell
piqwen stop -Force
```

Only run full benchmark comparisons after smoke passes. Require visible content, sane `finish_reason`, no hangs, and wall-time improvement. Do not judge by TPS alone.

Test endpoint:

```powershell
.\scripts\03-test-qwen-endpoint.ps1
```

Test direct GBNF:

```powershell
.\scripts\06-test-gbnf-direct.ps1
```

Start GBNF proxy:

```powershell
.\scripts\07-start-gbnf-proxy.ps1
```

If GBNF proxy breaks Pi streaming or latency, use baseline.

Write Pi baseline config:

```powershell
.\scripts\04-write-pi-config.ps1 -Mode baseline
```

Write Pi GBNF proxy config:

```powershell
.\scripts\04-write-pi-config.ps1 -Mode gbnf-proxy
```

Benchmark endpoint:

```powershell
.\scripts\08-benchmark-endpoint.ps1 -BaseUrl http://127.0.0.1:8080/v1 -NoThink -MaxTokens 192
.\scripts\08-benchmark-endpoint.ps1 -BaseUrl http://127.0.0.1:8081/v1 -NoThink -MaxTokens 192
```

Debug one response:

```powershell
.\scripts\09-debug-one-completion.ps1 -Prompt "Say hello directly. /no_think"
```

Wrapper equivalents:

```powershell
piqwen start
piqwen agent
piqwen agent-nothink
piqwen toolcheck
piqwen ngram-simple
piqwen ngram-mod-safe
piqwen ngram-mod
piqwen stop -Force
piqwen smoke ngram-mod-safe
piqwen gbnf-test
piqwen gbnf-proxy
piqwen bench -BaseUrl http://127.0.0.1:8080/v1 -NoThink -MaxTokens 192
piqwen debug -Prompt "Say hello directly. /no_think"
piqwen config -Mode baseline
piqwen config -Mode gbnf-proxy
```

See `docs\optimization-experiments.md` for the benchmark matrix and caveats.

## Recommended next tests

1. Write Pi agent config:

   ```powershell
   .\scripts\04-write-pi-config.ps1 -Mode agent
   ```

2. Start normal agent mode:

   ```powershell
   piqwen stop -Force
   piqwen agent
   ```

3. In the target repo:

   ```powershell
   cd C:\ivy
   pi
   ```

4. Paste:

   ```text
   tasks\fact-verified-mini-audit.md
   ```

5. If that passes, try:

   ```powershell
   piqwen stop -Force
   piqwen agent-highctx-safe
   ```

6. Only if safe mode passes:

   ```powershell
   piqwen stop -Force
   piqwen agent-highctx
   ```

Warnings:

- Do not trust broad audits without an evidence ledger.
- Do not use highctx as default until tested.
- Do not use ngram as default; benchmark showed no useful speedup.
- If Pi prints raw `<tool_call>`, test `agent-nothink` and check provider config.

## Suggested Operating Style

Use short, bounded prompts. Ask for one file or one narrow behavior change at a time. Put `AGENTS.md` into repos where you want Pi to follow stricter local-agent rules.

The task templates in `tasks\` are meant to be pasted into Pi when you need repeatable workflows:

- `readonly-scout.md`
- `bounded-patch.md`
- `fix-from-error-log.md`
- `test-generator.md`
- `fact-verified-mini-audit.md`
- `fact-verified-full-audit.md`
- `plan-first-bounded-patch.md`
- `audit-to-first-patch.md`

The skill scaffolds in `skills\` define stricter local-agent behavior:

- `fact-verified-audit.md`
- `plan-first-coding.md`

## Troubleshooting

`pi` not recognized:

Run:

```powershell
$env:Path += ";$env:APPDATA\npm"
where.exe pi
```

For a permanent user PATH fix, run the command printed by `scripts\01-install-pi.ps1 -FixPath`.

`llama-server` not found:

Edit `config\qwen-server.example.env.ps1` and set `LLAMA_SERVER_EXE` to the real path.

`/v1/models` returns nothing:

Check that `scripts\02-start-qwen-server.ps1` is still running. Then run `scripts\03-test-qwen-endpoint.ps1`. If the server started without `--alias` support, the model ID may be the GGUF filename instead of `qwen3.6-35b-a3b-local`.

Model ID mismatch:

Update both `QWEN_MODEL_ALIAS` in `config\qwen-server.example.env.ps1` and the model `id` in `config\pi-models.local-qwen.json`, then rerun `scripts\04-write-pi-config.ps1`.

Server too slow:

Lower context first, for example `QWEN_CTX = "8192"` or `"16384"`. Keep prompts smaller and start a new Pi session for unrelated work.

Context too high:

If startup fails, outputs stall, or Windows starts paging heavily, reduce `QWEN_CTX`. `32768` is useful but not guaranteed stable for every task on 8 GB VRAM.

Out-of-memory / VRAM issues:

Lower `QWEN_CTX`, keep KV cache quantization enabled when supported, close GPU-heavy apps, and avoid huge multi-file one-shot prompts.

Windows PowerShell execution policy:

Use:

```powershell
powershell -ExecutionPolicy Bypass -File C:\Users\arahe\piqwen\scripts\00-check-prereqs.ps1
```

This bypasses policy for that script invocation only.

Pi rejects `models.json`:

This setup avoids optional fields that commonly break Pi parsing. If you add experimental fields such as `thinkingFormat`, remove them if Pi fails to start.

Empty benchmark content with nonzero tokens:

This usually means Qwen spent the whole budget in thinking, or llama.cpp returned the answer in `reasoning_content` / `reasoning` instead of visible `content`. Use:

```powershell
.\scripts\08-benchmark-endpoint.ps1 -NoThink -MaxTokens 192
.\scripts\09-debug-one-completion.ps1
```

Do not compare ngram modes until content and reasoning extraction look sane.

GBNF troubleshooting:

Test direct GBNF with the tiny `grammars\json_ok.gbnf` path first:

```powershell
.\scripts\06-test-gbnf-direct.ps1
```

If direct GBNF fails, try proxy mode. If proxy mode also fails, leave GBNF disabled and use structured prompt templates only.
