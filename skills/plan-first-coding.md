# Plan-First Coding Skill

Use this when local Qwen should make a bounded code change.

Rules:
1. Inspect relevant files first.
2. Write a short plan.
3. Ask up to 5 clarifying questions only if necessary.
4. Create an internal TODO list in the response, not a file unless asked.
5. Wait for approval before editing unless the prompt explicitly says implement now.
6. Implement one bounded step at a time.
7. Run only targeted checks.
8. Report exact files changed.
9. Stop after two failed attempts.

Patch prompt must define:
- allowed files
- forbidden files
- acceptance criteria
- tests/checks to run
- stop conditions
- rollback risk
