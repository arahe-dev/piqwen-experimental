# Structured Fix From Error Log

Start your answer with exactly:

GOAL: one line
CAUSE: one line
PATCH: one line
VERIFY: one line

Then fix only the pasted failure.

Rules:
- Fix only the error shown in the pasted log.
- Do not run broad scans.
- Do not run the full test suite unless asked.
- Stop if the architecture is unclear.
- Output files changed, focused check, result, and remaining risks.
