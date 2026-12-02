# ASSUMPTIONS - planning registry

**Updated:** 2026-12-01 · **Maintained by:** plan-foundation / plan-master

Label every entry: **Confirmed** | **Inference** | **Unverified** | **Rejected**

| ID | Assumption | Label | Source | Notes |
|----|------------|-------|--------|-------|
| A1 | The project name is pizote.extract | Confirmed | Operator, 2026-12-01 | Written into `.cursorrules:L44` and `.cursorrules:L48` on approval |
| A2 | Dev workflow follows `.cursorrules` once project tokens are filled | Unverified | `.cursorrules:L44` | 34 `REPLACE:` tokens remain |
| A3 | The app runs under Docker | Confirmed | Founder intent, doc 01 §Founder intent | |
| A4 | The app reaches the document API on the local network or over the internet | Confirmed | Founder intent; `integration-server-aiepic-app.md:L5` | |
| A5 | v1 accepts a file of any size | Confirmed | Operator, 2026-12-01 | Operator will raise the cap on the brief API. The cited cap is still 20 MB (`integration-server-aiepic-app.md:L68`) |
| A6 | The client waits up to 2 hours for a result | Confirmed | Founder intent | Client wait. Separate from the API's 15-minute `stir` wait |
| A7 | Results are complete text files in a mapped folder, with no manual copy | Confirmed | Operator success criterion, 2026-12-01 | |
| A8 | A failed file does not stop the rest of the batch | Confirmed | Operator, 2026-12-01 | |
| A9 | Each failed file is logged and that log is visible to the team | Confirmed | Operator, 2026-12-01 | |
| A10 | The operator will remove the 20 MB cap on the brief API | Confirmed | Operator, 2026-12-01 | The change is not yet observed |
| A11 | "Nothing" out of v1 means v1 is only the in-scope list in doc 01 | Inference | Operator "d3. nothing" | Extra products need a new decision |
| A12 | The NFR table in doc 04 §NFRs is the v1 target set | Confirmed | Operator "yes", 2026-12-01 | Rows marked assumed were accepted as a set. Stated rows stay stated |
| A13 | v1 stores Batch, Document, Text file, Failure log, and one Settings record | Confirmed | Operator "yes", 2026-12-01 | Volume class K. Document bytes, text, filenames, and failure logs are Confidential |
| A14 | The brief REST API is the only external system in v1 | Confirmed | Operator "yes", 2026-12-01 | Government, payments, SSO, webhooks, and EDI are out |
| A15 | There is no brief sandbox. Targets are the LAN address and `https://server.aiepic.app` | Confirmed | Operator "yes", 2026-12-01 | Assumed from the cited contract, then accepted |
| A16 | Every call sends filename, file, and mode. Settings are task, summarize, title, and language | Confirmed | Operator "yes", 2026-12-01 | Resolves U8 |
| A17 | HTTP 429 or 503 fails that file, logs it, and the batch continues | Confirmed | Operator "yes", 2026-12-01 | No automatic retry |
| A19 | The default mode is `slow`, and `slow` is supported | Confirmed | Operator, 2026-12-01 | Written into `integration-server-aiepic-app.md`. Wait and GPU behavior are not specified |
| A20 | v1 is a Python standard-library web app in Docker, storing files on a mapped volume, with no database | Inference | Operator "proceed now"; brief samples are Python | Taken before P2. Operator can replace it |

## Rejected

| ID | Assumption | Reason |
|----|------------|--------|
| A18 | The team picks `stir` or `force` on each call, with no default | Operator set the default to `slow` |

## Review log

| Date | Reviewer | Action |
|------|----------|--------|
| 2026-12-01 | plan-foundation | Probe iteration 2. A5 and A7 confirmed. Added A8–A11. |
| 2026-12-01 | plan-foundation | A12. Operator accepted the NFR set. |
| 2026-12-01 | plan-foundation | A13. Operator accepted the provisional data model. |
| 2026-12-01 | plan-foundation | A14. Brief API is the only external system. |
| 2026-12-01 | plan-foundation | A15–A17 accepted. A18 inferred because mode has no accepted default. |
| 2026-12-01 | plan-foundation | A18 rejected. A19: default mode is slow. Cited contract does not list it yet. |
