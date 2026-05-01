# Audit To First Patch

Input: paste a fact-verified audit.

Goal:
Convert the audit into exactly one low-risk patch task.

Rules:
- Choose one patch only.
- Prefer correctness, tests, or documentation over broad refactors.
- Do not invent new findings not present in the audit evidence ledger.
- Include allowed files and forbidden files.
- Include acceptance criteria.
- Include targeted checks.
- Include stop conditions.
- Include rollback risk.

Output:
1. Patch title.
2. Why this patch first.
3. Allowed files.
4. Forbidden files.
5. Implementation plan.
6. Acceptance criteria.
7. Targeted checks.
8. Stop conditions.
9. Rollback risk.
