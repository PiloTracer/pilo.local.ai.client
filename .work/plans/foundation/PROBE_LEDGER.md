# pizote.extract — probe ledger

**Scope:** foundation P0 plus D5, D6, and D7 · **Updated:** 2026-12-01 · **Iterations:** 7 · **Coverage:** 82% (D9 and D10 are not in this score yet)

P0 product exit remains met. This is not plan-master-ready.

Coverage = (2 + 0.5 + 2 + 0.5 + 2 + 0.5 + 1 + 0.5) / 11 = 82%. Weights: D1=2, D2=1, D3=2, D4=1, D5=2, D6=1, D7=1, D8=1. Confidence: high=1.0, med=0.5, low=0.0.

## Coverage

| Dim | Topic | Status | Conf | Evidence / source | Iter |
|-----|-------|--------|------|-------------------|------|
| D1 ★ | Product intent and success | confirmed | high | Verbatim intent in `.work/plans/foundation/20261201-01-pizote-extract-initial-scope.md` §Founder intent. Success stated by the operator 2026-12-01: a dropped batch becomes complete text files in the mapped folder with no manual copy. | 2 |
| D2 | Audience / personas | partial | med | Operator: "a team." Roles and team size are not named. | 2 |
| D3 ★ | Scope in / out | confirmed | high | In-scope list in doc 01 §Product scope. Operator: out of v1 is "nothing." Bound as that in-scope list only (A11). | 2 |
| D4 | Functional capabilities | partial | med | Settings named in doc 02 (mode, task, summarize, title, language). Not yet mapped to bounded contexts. | 6 |
| D5 ★ | NFRs | confirmed | high | Operator accepted the set on 2026-12-01. Targets in `.work/plans/foundation/20261201-04-foundation-architecture.md` §NFRs. | 3 |
| D6 | Integrations | partial | med | Grill accepted. `slow` is supported and is the default in `integration-server-aiepic-app.md`. Wait behavior of `slow` is U12. | 7 |
| D7 | Data model and sensitivity | confirmed | high | Operator accepted the model on 2026-12-01. Entities, volume class K, and Confidential draft in doc 01 §Data model. | 4 |
| D8 | Constraints | partial | med | Docker, 2-hour client wait, and any file size are stated. Operator will raise the brief API cap. Budget, timeline, and team size are unstated. | 2 |

Status: `confirmed` | `partial` | `unknown` · Conf: `high` | `med` | `low` · ★ = gate-blocking.

## Open probes (carried to next iteration)

- U12: what `slow` does, and when the contract file lists it → blocks a current brief contract

## Deferred (→ UNKNOWNS.md)

- U9: How many people, and which roles? · owner=operator · blocks=personas doc

## Iteration log

| Iter | Date | Coverage | Dimensions touched | Notes |
|------|------|----------|--------------------|-------|
| 1 | 2026-12-01 | 43% | D1, D2, D3, D4, D8 | Assessment. Questions asked. |
| 2 | 2026-12-01 | 79% | D1, D2, D3, D4, D8 | Answers recorded. P0 product exit met. |
| 3 | 2026-12-01 | 83% | D5 | NFR set accepted and written to doc 04. |
| 4 | 2026-12-01 | 85% | D7 | Data model accepted and written to doc 01. |
| 5 | 2026-12-01 | 82% | D6 | Brief selected. Grill asked, not answered. |
| 6 | 2026-12-01 | 86% | D6, D4 | Grill accepted. U8, U10, U11 resolved. |
| 7 | 2026-12-01 | 82% | D6 | Default mode is slow. Cited contract does not list it. |
