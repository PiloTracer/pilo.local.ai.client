# pizote.extract — Architecture foundation (proposal)

The architecture proposal for pizote.extract. This is not the master implementation plan.

**Status:** Draft — 2026-12-01
**Needs:** the adjacency answer, then stack and the §14 gate. NFRs, the data model, and the brief grill are accepted.

**References:** `.work/plans/foundation/20261201-01-pizote-extract-initial-scope.md` · `integration-server-aiepic-app.md` · `.cursorrules`

## Decisions needed

none in this file. The NFR set was accepted.

## Open questions

1. Bounded contexts, stack, and repository layout — later phases.

## NFRs

Accepted as a set on 2026-12-01. `stated` means the operator said it. `assumed` means a baseline the operator accepted without changing.

| Area | Target | Label |
|------|--------|-------|
| Extraction wait | Finish or fail within 2 hours | stated |
| File size | Any size | stated |
| Drop, pick, and failure-log screen | p50 under 0.5 s, p95 under 2 s, p99 under 5 s | assumed |
| In flight to the brief API | 1 document. The local batch queues the rest | assumed |
| Uptime | Works when the brief host answers. That host sleeps (`integration-server-aiepic-app.md:L10`) | stated |
| RPO | 0 for text files already in the mapped folder | assumed |
| RTO | Restart the container within 15 minutes | assumed |
| Auth | Brief token in env only. No separate login in v1 | assumed |
| Retention | Files stay until the team deletes them. The mapped folder is the export | assumed |
| UI language | English | assumed |
| Accessibility | WCAG 2.2 AA on the drop and failure-log screens | assumed |
| New spend | $0 in v1. Uses the existing brief host | assumed |

## 1. First principles

1. A dropped batch becomes complete text files in the mapped folder, or a visible failure that does not stop the other files.
2. Evidence over memory.
3. One team, one deployment. Tenancy is not decided.

## 2. Bounded contexts

none yet. Chosen in a later phase.

## 3. Highest-risk path

A dropped batch must become complete text files, or a visible failure log, with no manual copy. The state machine, idempotency, and polling design are not written yet.

## 4. Technology stack

none yet. P2 has not run. `DOCS_TECH_STACK.md` is still the bootstrap template.

## 5. Repository layout

none yet.

## 6. Security summary

Token handling and "no separate login" are NFR rows above. The threat model is not written yet.

## 7. Observability summary

The failure log is visible to the team. Metrics and traces are not named yet.

## 8. Testing strategy

none yet. Test command tokens in `.cursorrules` are still unfilled.

## 9. ADR register

none yet.

## 10. Foundation gate checklist

- [ ] Docs 01–04 consistent
- [x] Registries seeded
- [ ] High-risk SPECs drafted or scheduled
- [ ] `DOCS_TECH_STACK.md` pins versions
- [ ] Directory map updated
- [x] No application code yet

This checklist is not passed. **plan-master-ready: no.**

## 11. Explicit deferrals

| Item | Deferred to | Owner |
|------|-------------|-------|
| Settings list | resolved in doc 02, 2026-12-01 | operator |
| Team roles | U9 | operator |
| Stack pins | U1 | owner |
| Brief API 20 MB cap | R4, A10 | operator |

## Next action

Answer whether any adjacent product is in a later version.
