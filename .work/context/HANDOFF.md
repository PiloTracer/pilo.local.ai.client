# HANDOFF - session boundary

## Session status

**Open:** 2026-12-01 - goal: Verify .cursorrules for a Docker document-extraction client of the brief API

**Updated:** 2026-12-01

**Closed:** -

**Repository state:** Operator ordered implementation on 2026-12-01 before plan-master-ready, before adjacency, and before stack ADRs. That is a waiver for this slice only. Not implementation-ready.

**Recommended pick-up file:** `.work/plans/NEXT.md`

**Lost or new?** Read `.ai/START_HERE.md` (from repo root).

---

## Fresh start - what the next session should do first

1. Run **`@session-control start`** (or follow the manual list in `session-control` skill).
2. Read **`.cursorrules`**.
3. Read **P0 initial scope** when present: `.work/plans/foundation/*-01-*-initial-scope.md`.
4. Read **this file** through §Fresh start, then §Open owner actions.
5. Read `.work/plans/NEXT.md`.
6. Read `.work/plans/ASSUMPTIONS.md`, `RISK_REGISTRY.md`, `UNKNOWNS.md`.

End with **`@session-control close`** (add `commit` / `commit push` only when requested). For mid-session checkpoints use **`@session-control commit`** or **`@session-control commit push`** (no close).

### Conditional reads (customize per project)

| If the task touches… | Read first |
|----------------------|------------|
| Product scope / foundation | `.work/plans/foundation/*-01-*.md` … `*-04-*.md` |
| Any code or new feature | `.work/standards/*CONVENTIONS*`, `*FEATURE_STANDARD*` |
| External integration | `*-02-*.md`, `.work/docs/integration/MANIFEST.txt` (if any) |
| Security | `.work/standards/*threat-model*` |
| Stack / topology | `REPLACE:TECH_STACK_DOC` |
| Master plan / milestones | `.work/plans/full/*-full-plan.md` |
| High-risk feature | Relevant `.work/features/<slug>/*-SPEC.md` |

---

## Open owner actions

| # | Action | Blocks | Owner |
|---|--------|--------|-------|
| - | (none) | | |

---

## What this cycle produced (audit history - skim last session only)

| Date | Session | Artifacts |
|------|---------|-----------|
| 2026-12-01 | GATE p0 | Name written to `.cursorrules:L44` and `.cursorrules:L48`. Gate passed. 34 `REPLACE:` tokens remain. |
| 2026-12-01 | p1-nfr | Operator accepted the NFR set. Recorded in `.work/plans/foundation/20261201-04-foundation-architecture.md`. |
| 2026-12-01 | p1-data-model | Operator accepted the provisional model. Recorded in doc 01 §Data model. |
| 2026-12-01 | p1-integrations | Grill accepted. No sandbox, named settings, no retry on 429 or 503. |
| 2026-12-01 | implementation slice | Operator said proceed. Contract lists `slow` as default. App is `app/`, Docker on port 8780. 11 tests passed in the image. |
| 2026-12-01 | rules and git | Axioms match the source snippet. 57 `REPLACE:` tokens remain. `.gitignore` added. `.env.dev` and `.env.prd` stay untracked. |

---

## Explicit unknowns (promoted from UNKNOWNS)

| ID | Summary | Blocks |
|----|---------|--------|
| - | | |

---

## Cross-LLM verification

- **Triggered:** no
- **Result:** -
- **Notes:** -
