# Fact-Verified Audit Skill

Use this for local Qwen repo audits where factuality matters more than breadth.

Rules:
- Every architectural claim must be backed by a file read, grep/search result, or command output.
- No architectural claim may appear in the final report unless it appears in the evidence ledger.
- Do not infer framework use from filenames.
- Do not infer tool count from memory.
- Do not claim LOC unless a count command was run.
- Do not say a file does X unless the file or relevant section was inspected.
- Separate verified facts, hypotheses, and recommendations.
- If a file was not inspected, mark claims about it as unverified.
- Prefer narrow targeted inspection over broad scanning.
- Do not edit files.
- Do not create files.
- Use read-only commands only.

Phases:
1. Repo map only.
2. Required file inspection.
3. Evidence ledger.
4. Claims table.
5. Recommendations.
6. Self-check against evidence.

Required evidence table:

| Claim | File/command inspected | Evidence observed | Confidence | What would falsify this |
|---|---|---|---|---|
