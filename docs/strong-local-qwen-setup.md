# Strong Local Qwen Setup Notes

## What piqwen already does well

- Local Qwen server wrapper.
- Stable baseline benchmark mode.
- No-think fast path.
- Pi tool-calling agent mode.
- Bounded local coding worker.
- ngram benchmark showed no daily-use benefit.

## What was holding it back

- Incomplete Pi/Qwen provider config.
- Weak one-shot audit scaffold.
- No mandatory evidence ledger.
- Possible context shift/compaction during long repo audits.
- Raw XML tool-call issue if parser/chat-template mismatch.
- Q4_K_M may be enough for patches but weaker for repo-level interpretation.

## Recommended operating modes

- `piqwen start`: benchmark/direct chat, reasoning off.
- `piqwen agent`: normal Pi agent mode, reasoning on.
- `piqwen agent-nothink`: fallback agent mode.
- `piqwen agent-highctx-safe`: first high-context experiment.
- `piqwen agent-highctx`: risky high-context experiment.

## Recommended workflow

1. Run a fact-verified mini-audit before a broad audit.
2. Require an evidence ledger before architecture claims.
3. Convert the audit into one plan-first bounded patch.
4. Run local targeted tests/checks.
5. Use GPT/Codex review for high-stakes decisions.

## Known failure modes

- Hallucinated framework/module roles.
- Stale assumptions from older repo files.
- Over-weighting large memory/router modules.
- Raw tool-call XML if tool parser breaks.
- OOM/slowness in highctx.

## Quant note

Q4_K_M is workable. Stronger quants like Q4_K_XL, Q5_K_XL, or UD-Q5-style may improve repo-level reasoning. Do not change quant until scaffold, provider, and highctx experiments are tested.
