# Fact-Verified Mini Audit

Target repo: `C:\ivy`

Run a read-only mini audit. Do not edit files. Do not create files.

Required inspections:
1. `ivy_agent_demo/tools.py`
   - exact tools exposed
   - evidence for each
2. `ivy_agent_demo/policy.py`
   - sandbox policy gate vs KV policy vs other
3. `ivy_agent_demo/ui_server.py`
   - FastAPI vs stdlib http.server vs other
4. `ivy_agent_demo/model_client.py`
   - subprocess.run vs subprocess.Popen vs HTTP calls
5. `ivy_agent_demo/agent_loop.py`
   - actual size using a command, not a guess
6. `README.md`, `ivy/CHARTER.md`, `ivy/PRD_PHASE1.md`
   - current Phase 1 focus

Rules:
- Every architectural claim must appear in the evidence ledger.
- Do not infer framework use from filenames.
- Do not claim LOC unless a count command was run.
- Separate verified facts, hypotheses, and recommendations.
- If a file was not inspected, mark claims about it as unverified.

Output sections:
1. Repo map.
2. Required file inspection summary.
3. Evidence ledger.
4. Claims table.
5. Recommendations.
6. Self-check against evidence.

Evidence ledger table:

| Claim | File/command inspected | Evidence observed | Confidence | What would falsify this |
|---|---|---|---|---|
