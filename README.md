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

If `ngram-mod` freezes or slows down, return to baseline.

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
.\scripts\08-benchmark-endpoint.ps1 -BaseUrl http://127.0.0.1:8080/v1
.\scripts\08-benchmark-endpoint.ps1 -BaseUrl http://127.0.0.1:8081/v1
```

Wrapper equivalents:

```powershell
piqwen start
piqwen ngram-simple
piqwen ngram-mod
piqwen gbnf-test
piqwen gbnf-proxy
piqwen bench -BaseUrl http://127.0.0.1:8080/v1
piqwen config -Mode baseline
piqwen config -Mode gbnf-proxy
```

See `docs\optimization-experiments.md` for the benchmark matrix and caveats.

## Suggested Operating Style

Use short, bounded prompts. Ask for one file or one narrow behavior change at a time. Put `AGENTS.md` into repos where you want Pi to follow stricter local-agent rules.

The task templates in `tasks\` are meant to be pasted into Pi when you need repeatable workflows:

- `readonly-scout.md`
- `bounded-patch.md`
- `fix-from-error-log.md`
- `test-generator.md`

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
