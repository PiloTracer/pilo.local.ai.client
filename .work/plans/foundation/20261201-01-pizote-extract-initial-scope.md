# pizote.extract — Initial exploration and scope

A local Docker app a team uses to drop documents, extract the full text, and save complete text files in a mapped folder.

**Status:** Draft — 2026-12-01
**Needs:** whether any adjacent product comes later. Integration grill is accepted. GATE p0 passed 2026-12-01.

## Audience and document purpose

Engineers use this doc for v1 boundaries. End-user help is out of scope here. The day-to-day users are a team (operator, 2026-12-01). Roles and team size are not named (U9).

## Decisions needed

none. The name edit was approved and applied.

## Open questions

1. How many people, and which roles? (U9)

## Assumption ledger

### Founder intent (verbatim - P0 capture)

> this project is a project that integrates with a local LLM to extract full content out of documents:   ./integration-server-aiepic-app.md   it can either connect through the internet, or through local network. This application is docker based, and I should be able to select a document, or just drop multiple documents to have them extracted, and also provide a series of settings to properly handle the process, the application should have no limit of file-size and timeout must be 2 hours, and the results should be received and downloaded to a predetermined location (probably mapped directory.

Name given later, same session: `pizote.extract`.

Probe answers, same session, verbatim:

> d2. a team
> d1. a dropped batch becomes complete text files in the mapped folder with no manual copy
> d3. nothing
> d4. the rest should continue, and proper log of the failed file must be recorded, and visible tothe user(s)
> d8. yes, any size. I will fix the limit on the other side.

### Confirmed facts (repository evidence)

- Project name is **pizote.extract**, written into `.cursorrules:L44` and `.cursorrules:L48` after approval on 2026-12-01. 34 other `REPLACE:` tokens remain.
- Users are a team.
- Success: a dropped batch becomes complete text files in the mapped folder with no manual copy.
- Out of v1: nothing beyond the in-scope list below (A11).
- A failed file does not stop the batch. The failure is logged and visible to the users.
- v1 accepts any file size. The operator will raise the cap on the brief API. The cited file still says 20 MB (`integration-server-aiepic-app.md:L68`).
- `.cursorrules` is the bootstrap template: 36 `REPLACE:` tokens. Protected (`.work/PROTECTED_SURFACES.json:L18`).
- Thin client. `AGENT_OS_SOURCE=/mnt/work/Projects/pilo.ai.logicbison` (`.cursorrules:L108`). No local `.ai/` tree.
- This repo is not a git repository (session start, 2026-12-01).
- The operator named `integration-server-aiepic-app.md`. That file states `POST /v1/documents`, a 20 MB file cap, and a 15-minute `stir` wait (lines 57–72).

### Inferences (plausible, not proven)

- A11: "nothing" out of v1 means the in-scope list is the whole product. A second product needs a new decision.
- A 2-hour timeout is the client wait. The API's 15-minute `stir` wait is a separate server limit.

### Unknowns (decide with stakeholders)

| # | Unknown | Impact |
|---|---------|--------|
| 1 | Team size and roles (U9) | Blocks the personas doc |

## Data model (provisional)

Accepted 2026-12-01. Volume class is K files, written in bursts when a batch is dropped. Draft classification is below. The P4 data-classification standard is not written yet.

| Entity | Relationship | Sensitivity |
|--------|--------------|-------------|
| Batch | One drop holds many documents | Internal |
| Document | One file in a batch | Confidential — bytes and filename |
| Text file | One per document that succeeds, in the mapped folder | Confidential — extracted text |
| Failure log | One per document that fails, visible to the team | Confidential — filename plus error |
| Settings | One record. Team sets task, summarize, title, and language. mode is sent on every call | Internal |

A document ends as a text file or a failure entry. Files and logs stay until the team deletes them.

## Product scope (v1)

### In scope

- Send documents for full-content extraction through the API in `integration-server-aiepic-app.md`.
- Reach that API on the local network or over the internet.
- Run as a Docker application for a team.
- Choose one document, or drop a batch.
- Send `filename`, `file`, and `mode` on every call. The default mode is `slow` (A19). The team sets `task`, `summarize`, `title`, and `language`.
- Accept a file of any size.
- Wait up to 2 hours.
- Write complete text files into a mapped folder. No manual copy.
- Keep going when one file fails. Log that file and show the log to the users.

### Out of scope (v1)

none. The operator said "nothing." v1 is the in-scope list above (A11).

## Non-functional expectations

Accepted 2026-12-01. The numbers live in `.work/plans/foundation/20261201-04-foundation-architecture.md` §NFRs. Stated: 2-hour extraction wait, any file size, availability follows the brief host. The other rows were an assumed baseline the operator accepted as a set.

## How `.cursorrules` applies

Core Principles 1–7 stay as written. No project override. The identity lines now say pizote.extract (`.cursorrules:L44`, `.cursorrules:L48`).

## Architecture directions (non-prescriptive - architecture foundation in doc 04)

Bounded contexts and stack are not chosen. **Architecture foundation (doc 04):** `.work/plans/foundation/20261201-04-foundation-architecture.md` — NFR section only. **Not** the master implementation plan (`*-full-plan.md`).

## Traceability

| Goal | Where |
|------|--------|
| Dropped batch becomes text files in the mapped folder | this file, §In scope |
| Failure stays visible and does not stop the batch | this file, §In scope; A8, A9 |
| Any file size | A5, A10; `integration-server-aiepic-app.md:L68` |
| Data model | this file, §Data model |
| Probe | `.work/plans/foundation/PROBE_LEDGER.md` |

## Next action

Answer whether any adjacent product is in a later version.
