# pizote.extract — Integration resources

Catalog of external systems for v1. Developers use this for the brief API contract. It is not the master implementation plan.

**Status:** Draft — 2026-12-01
**Needs:** nothing for this grill. The operator accepted the three defaults on 2026-12-01. Adjacent products are the next question.

**Audience:** developers calling the brief API.

**Goal:** One place for the brief contract. Claims below are cited from `integration-server-aiepic-app.md` or from an operator answer.

## Decisions needed

none yet. The operator confirmed the brief API is the only external system.

## Open questions

none from this grill.

Accepted 2026-12-01:

- No separate sandbox. The targets are the LAN address and `https://server.aiepic.app`.
- Every call sends `filename`, `file`, and `mode`. The default mode is `slow`, and `slow` is supported (`integration-server-aiepic-app.md`). Settings expose `task`, `summarize`, `title`, and `language`. Wait behavior of `slow` is U12.
- HTTP 429 or 503 fails that file, logs it, and the batch continues. No automatic retry.

## 1. How to use this document

The contract source is `integration-server-aiepic-app.md` at the repo root. It was supplied by the operator. It is not copied under `.work/docs/integration/`. No `MANIFEST.txt` yet, because nothing was downloaded.

## 2. Systems in scope

| System | Role | Status |
|--------|------|--------|
| Brief REST API | Extract full text from one document per call | In v1. Operator confirmed it is the only external system, 2026-12-01 |
| Mapped folder | Writes text files on the app's own disk | Not an external system |

Out of v1: government APIs, payments, single sign-on, webhooks, EDI or XSD exchange.

| From | Base URL | TLS |
|------|----------|-----|
| LAN | `https://192.168.100.5:31281` | No client certificate. TLS verification is skipped (`integration-server-aiepic-app.md:L5`) |
| Internet | `https://server.aiepic.app` | Cloudflare. System trust store (`integration-server-aiepic-app.md:L6`) |

`POST /v1/documents` (`integration-server-aiepic-app.md:L57`). Required body fields: `filename`, `file` (base64). `mode` may be omitted and then means `slow`. Allowed values are `slow`, `stir`, and `force`. Behavior of `slow` beyond the name is U12. Optional: `task` (`text`, `table`, `figure`), `summarize`, and `title` plus `language` (`en` or `es`) when summarizing.

The cited file still caps uploads at 20 MB (line 68). The operator will raise that cap (A10). `stir` waits 15 minutes, then HTTP 429 (line 72).

## 3. Authentication

Bearer token. The app keeps it in env only (accepted NFR). The token value is not in this repo. A call with no token is rejected (`integration-server-aiepic-app.md:L142`).

## 4. Rate limits and errors

| HTTP | Meaning | Source |
|------|---------|--------|
| 401 | Missing or wrong token | line 136 |
| 400 | Bad mode, empty, too big, or unreadable | line 137 |
| 409 | Stop pressed. Nothing saved | line 138 |
| 429 | `stir` waited 15 minutes and the article was still running | line 139 |
| 503 | The model server did not answer | line 140 |

One extraction in flight is the accepted NFR. The cited note says Qwen and GLM-OCR do not run together (line 120).

The reply body includes `text`, `kind`, `pages`, `ocr`, `truncated`, `model`, and `elapsed_ms` (lines 106–115). The app writes `text` into the mapped folder.

## 5. Verification log

| Date | Checker | Action |
|------|---------|--------|
| 2026-12-01 | plan-foundation | Read `integration-server-aiepic-app.md`. No live call. No download. |
| 2026-12-01 | plan-foundation | Operator accepted sandbox, v1 fields, and no retry on 429 or 503. |
| 2026-12-01 | plan-foundation | Operator set default mode to `slow`. Re-read the contract file: `slow` is not listed. |

## 6. Open integration unknowns

U8, U10, and U11 are resolved. No download, so no `MANIFEST.txt`.

## Next action

Answer whether any adjacent product is in a later version.
