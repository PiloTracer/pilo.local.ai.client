# RISK_REGISTRY - planning registry

**Updated:** 2026-12-01 · **Maintained by:** plan-foundation / plan-master

Status: **Open** | **Mitigated** | **Accepted** | **Closed**

| ID | Risk | Category | Likelihood | Impact | Mitigation | Status | Owner |
|----|------|----------|------------|--------|------------|--------|-------|
| R1 | Scope creep before foundation complete | process | M | M | Operator set v1 exclusions to none. v1 stays the in-scope list in doc 01 (A11). No broad coding until implementation-ready | Open | eng |
| R2 | Agent marks gate pass without evidence | process / agent | M | M | `.cursorrules` Completion Gate; code-verify | Mitigated | eng |
| R3 | Secrets committed to git | security | L | H | `.cursorrules` secrets scan; pre-commit | Open | eng |
| R4 | v1 accepts any file size while the cited API still refuses files over 20 MB | product | H | H | Operator will raise the cap on the brief API (A10). Promise stands. Cap remains 20 MB in `integration-server-aiepic-app.md:L68` until that change is observed | Open | operator |
| R6 | Extraction stops while the brief host sleeps | operations | H | M | NFR states no uptime percent. Internet name stops when that computer sleeps (`integration-server-aiepic-app.md:L10`) | Accepted | operator |
| R7 | Confidential documents sit behind no app login | security | M | H | Accepted NFR: the Docker host is the boundary. Filesystem permissions on the mapped folder are not specified | Open | operator |

## Review log

| Date | Reviewer | Action |
|------|----------|--------|
| 2026-12-01 | plan-foundation | Probe iteration 2. R4 mitigation is now "operator raises the brief API cap." R1 notes the empty exclusion list. |
| 2026-12-01 | plan-foundation | R6 accepted with the NFR uptime target. |
| 2026-12-01 | plan-foundation | R7 from the accepted data classification plus no separate login. |
