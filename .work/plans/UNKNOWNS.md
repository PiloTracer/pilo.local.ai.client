# UNKNOWNS - planning registry

**Updated:** 2026-12-01 · **Maintained by:** plan-foundation / plan-master

| ID | Question / blocker | Blocks | Owner | Status |
|----|-------------------|--------|-------|--------|
| U1 | Primary stack pins not finalized in `DOCS_TECH_STACK.md` | Implementation start | owner | Open |
| U2 | CI platform choice | Pipeline design | eng | Open |
| U3 | Who uses pizote.extract day to day? | GATE p0 (D2) | operator | Resolved 2026-12-01 — a team |
| U4 | What measurable outcome counts as success? | D1 confirmed | operator | Resolved 2026-12-01 — dropped batch becomes complete text files in the mapped folder, no manual copy |
| U5 | What is out of scope for v1? | D3 confirmed | operator | Resolved 2026-12-01 — nothing. Bound by A11 |
| U6 | When one file in a dropped batch fails, do the others continue? | D4 | operator | Resolved 2026-12-01 — yes, and the failure is logged and visible |
| U7 | Does v1 promise files of any size despite the 20 MB API cap? | v1 scope, R4 | operator | Resolved 2026-12-01 — yes. Operator will fix the cap on the brief API |
| U8 | Which settings does the team set? | D4 confirmed | operator | Resolved 2026-12-01 — task, summarize, title, language. mode is sent on every call |
| U9 | How many people are on the team, and which roles? | Personas doc | operator | Open |
| U10 | Is there a brief sandbox besides the LAN and internet addresses? | Doc 02 complete | operator | Resolved 2026-12-01 — no. LAN and server.aiepic.app only |
| U11 | On HTTP 429 or 503, retry inside the 2-hour wait or fail that file? | Client error behavior | operator | Resolved 2026-12-01 — fail that file, log it, continue the batch |
| U12 | What does mode `slow` wait for, if anything? | Accurate client expectations | operator | Open — supported and default are recorded. Behavior is not |

## Review log

| Date | Reviewer | Action |
|------|----------|--------|
| 2026-12-01 | plan-foundation | Probe iteration 2. Resolved U3–U7. Added U8 and U9. |
| 2026-12-01 | plan-foundation | Added U10 and U11 for the brief integration grill. |
| 2026-12-01 | plan-foundation | Resolved U8, U10, and U11. |
| 2026-12-01 | plan-foundation | U12. Default mode is slow. The cited file does not describe it. |
