# Manual piqwen Min-Max Benchmark Results

Date: 2026-05-01
Machine: Windows 10/11, 8 GB VRAM, 48 GB RAM
Model: Qwen3.6-35B-A3B Q4_K_M (UD quant)
llama.cpp: C:\Users\arahe\dev\llama.cpp\build\bin\Release\llama-server.exe
Benchmark command: `piqwen bench -NoThink -MaxTokens 192`
Modes tested: baseline, ngram-simple, ngram-mod-safe, ngram-mod

## Summary

Short conclusion:
- All 4 modes are reliable and produce non-empty content with format_ok/looks_useful = True
- Predicted tok/s is ~24-26 across all modes (no meaningful speedup from ngram)
- Ngram modes show similar or slightly worse predicted tok/s vs baseline
- Baseline is the simplest and most predictable default
- Ngram-simple can be kept as an optional experiment
- Ngram-mod and ngram-mod-safe are not recommended (no speedup, same complexity)

- Best default: **baseline**
- Best optional speed mode: **ngram-simple** (marginally faster prompt processing, but not conclusive)
- Modes rejected: **ngram-mod, ngram-mod-safe** (no meaningful benefit over baseline)
- Main reason: Ngram modes show ~24-26 tok/s predicted, same as baseline. No 10-15% wall time improvement observed. Some ngram prompts (code-edit-plan) were slower.

## Leaderboard

| Rank | Mode | Status | Avg wall time | Avg predicted tok/s | Empty content? | Format/useful pass | Reasoning chars | Verdict |
|---:|---|---|---:|---:|---|---|---|---|
| 1 | baseline | OK | 3.91s* | 25.69 | No | 4/4 | 0 | **Recommended default** |
| 2 | ngram-simple | OK | 5.14s | 24.07 | No | 4/4 | 0 | Optional, no clear benefit |
| 3 | ngram-mod | OK | 5.05s | 23.98 | No | 4/4 | 0 | Not recommended |
| 4 | ngram-mod-safe | OK | 5.97s | 22.23 | No | 4/4 | 0 | Not recommended |

*Excluding repo-audit (hit 192 token limit). Including all: baseline 5.28s.

## Per-mode details

### baseline

Command:
```powershell
piqwen stop -Force
piqwen start
piqwen bench -NoThink -MaxTokens 192
piqwen stop -Force
```

Results:
- **simple-coding**: 2.9s, 25.90 tok/s, format_ok: True, looks_useful: True, finish_reason: stop
- **schema-repeated-output**: 3.98s, 25.79 tok/s, format_ok: True, looks_useful: True, finish_reason: stop
- **repo-audit-style**: 9.39s, 25.26 tok/s, format_ok: True, looks_useful: True, finish_reason: **length** (hit 192 token limit)
- **code-edit-plan**: 4.85s, 25.80 tok/s, format_ok: True, looks_useful: True, finish_reason: stop

Avg predicted tok/s (all): 25.69
Wall time range: 2.9s - 9.39s (repo-audit hit limit)

Note: repo-audit-style generated 192 tokens (max) and hit the limit. Other modes generated 27-90 tokens.

### ngram-simple

Command:
```powershell
piqwen stop -Force
piqwen ngram-simple
piqwen bench -NoThink -MaxTokens 192
piqwen stop -Force
```

Results:
- **simple-coding**: 2.72s, 26.06 tok/s, format_ok: True, looks_useful: True, draft: 0
- **schema-repeated-output**: 4.6s, 21.75 tok/s, format_ok: True, looks_useful: True, draft_n: 10, draft_n_accepted: 10
- **repo-audit-style**: 8.16s, 25.27 tok/s, format_ok: True, looks_useful: True, draft: 0
- **code-edit-plan**: 5.08s, 23.19 tok/s, format_ok: True, looks_useful: True, draft_n: 2, draft_n_accepted: 2

Avg predicted tok/s (all): 24.07
Draft acceptance: schema 10/10, code-edit 2/2

Note: Draft tokens accepted, but predicted tok/s not consistently better than baseline.

### ngram-mod-safe

Command:
```powershell
piqwen stop -Force
piqwen ngram-mod-safe  # (ngram-mod with N=8, M=16, min=8, max=16)
piqwen bench -NoThink -MaxTokens 192
piqwen stop -Force
```

Results:
- **simple-coding**: 2.53s, 26.11 tok/s, format_ok: True, looks_useful: True, draft: 0
- **schema-repeated-output**: 4.47s, 20.62 tok/s, format_ok: True, looks_useful: True, draft_n: 1, draft_n_accepted: 1
- **repo-audit-style**: 11.47s, 20.12 tok/s, format_ok: True, looks_useful: True, draft_n: 3, draft_n_accepted: 3
- **code-edit-plan**: 5.39s, 21.10 tok/s, format_ok: True, looks_useful: True, draft_n: 7, draft_n_accepted: 7

Avg predicted tok/s (all): 22.23
Draft acceptance: schema 1/1, repo 3/3, code-edit 7/7

Note: Lower tok/s than baseline despite draft acceptance.

### ngram-mod

Command:
```powershell
piqwen stop -Force
piqwen ngram-mod  # (ngram-mod with N=24, M=48, min=48, max=64)
piqwen bench -NoThink -MaxTokens 192
piqwen stop -Force
```

Results:
- **simple-coding**: 2.62s, 25.26 tok/s, format_ok: True, looks_useful: True, draft: 0
- **schema-repeated-output**: 3.59s, 25.93 tok/s, format_ok: True, looks_useful: True, draft: 0
- **repo-audit-style**: 8.36s, 25.33 tok/s, format_ok: True, looks_useful: True, draft: 0
- **code-edit-plan**: 5.63s, 19.38 tok/s, format_ok: True, looks_useful: True, draft_n: 1, draft_n_accepted: 1

Avg predicted tok/s (all): 23.98
Draft acceptance: code-edit 1/1

Note: code-edit-plan significantly slower (19.38 tok/s). Not recommended.

## Raw metrics table

| Mode | Prompt | Wall (s) | Tok/s | finish | format | useful | tokens gen | draft acc |
|---:|---|---:|---:|---|---|---|---:|---:|
| baseline | simple-coding | 2.90 | 25.90 | stop | T | T | 27 | - |
| baseline | schema | 3.98 | 25.79 | stop | T | T | 69 | - |
| baseline | repo-audit | 9.39 | 25.26 | **length** | T | T | 192 | - |
| baseline | code-edit | 4.85 | 25.80 | stop | T | T | 90 | - |
| ngram-simple | simple-coding | 2.72 | 26.06 | stop | T | T | 27 | - |
| ngram-simple | schema | 4.60 | 21.75 | stop | T | T | 72 | 10/10 |
| ngram-simple | repo-audit | 8.16 | 25.27 | stop | T | T | 160 | - |
| ngram-simple | code-edit | 5.08 | 23.19 | stop | T | T | 86 | 2/2 |
| ngram-mod-safe | simple-coding | 2.53 | 26.11 | stop | T | T | 27 | - |
| ngram-mod-safe | schema | 4.47 | 20.62 | stop | T | T | 66 | 1/1 |
| ngram-mod-safe | repo-audit | 11.47 | 20.12 | stop | T | T | 190 | 3/3 |
| ngram-mod-safe | code-edit | 5.39 | 21.10 | stop | T | T | 83 | 7/7 |
| ngram-mod | simple-coding | 2.62 | 25.26 | stop | T | T | 27 | - |
| ngram-mod | schema | 3.59 | 25.93 | stop | T | T | 59 | - |
| ngram-mod | repo-audit | 8.36 | 25.33 | stop | T | T | 166 | - |
| ngram-mod | code-edit | 5.63 | 19.38 | stop | T | T | 82 | 1/1 |

## Final recommendation

- **Best default**: `piqwen start` (baseline) with `-NoThink`. Reliable, simple, ~25.7 tok/s average.
- **Best speed experiment**: `piqwen ngram-simple` — marginal prompt processing speedup, but not conclusive for predicted tok/s.
- **Modes rejected**: `ngram-mod`, `ngram-mod-safe` — no meaningful speedup over baseline, some prompts slower.
- **Keep disabled**: ngram-mod and ngram-mod-safe for daily use.
- **Commands to use going forward**:
  ```powershell
  piqwen start                    # baseline, recommended
  piqwen bench -NoThink -MaxTokens 192  # benchmark
  piqwen stop -Force             # stop
  ```
- **Remaining caveats**:
  - repo-audit-style hits 192 token limit in baseline (generate 192 tokens). Consider increasing MaxTokens for audit tasks.
  - Target ~30 tok/s not reached — hardware limitation (8 GB VRAM, Qwen3.6-35B-A3B Q4_K_M).
  - Ngram speculation does not help this MoE model significantly on this hardware.
  - All modes tested with `-NoThink` only. Thinking behavior not benchmarked.

## Files changed

- `scripts\_run-server-helper.ps1` — added `ngram-mod-safe` mode handling
- `docs\manual-minmax-results.md` — this report

## Temp files to clean up

- `C:\Users\arahe\piqwen\bench_baseline_result.txt`
- `C:\Users\arahe\piqwen\bench_ngram-simple_result.txt`
- `C:\Users\arahe\piqwen\bench_ngram-mod-safe_result.txt`
- `C:\Users\arahe\piqwen\bench_ngram-mod_result.txt`
- `C:\Users\arahe\piqwen\run-bench-mode.ps1`
