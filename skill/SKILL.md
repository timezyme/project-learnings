---
name: project-learnings
description: Append a compact, one-line learning to the project's docs/learnings.md file.
---

# Project Learnings

Learnings are injected into every prompt via hook. Every character costs
context budget. **Keep them dense.**

## When to Use

- After fixing a non-obvious bug
- After a project-specific quirk or gotcha
- After a user correction ("no, do it this way")
- After a workaround for a library or API limitation

## Format

One line per learning. Append as a bullet under the matching `##` topic
heading (create one if none fits):

```
- **<trigger>** → <action> — <reason if non-obvious> [YYYY-MM-DD]
```

- **trigger** — the situation in ≤8 words; backticks for code/APIs
- **action** — imperative; no "you should" / "make sure to" / "remember to"
- **reason** — only if non-obvious; skip if the action implies it
- **date** — `[YYYY-MM-DD]` suffix, optional but helps staleness triage

**Hard cap: 160 chars per line.** If it won't fit, split into two atomic
learnings or move the detail to project docs and link.

## Verbose → Compact

BAD — old format, 7 lines / ~340 chars:

```markdown
### Durable Object alarm() needs explicit error handling
**Date:** 2026-04-05
**Context:** When using DO alarms in Cloudflare Workflows

The alarm() handler does not retry on uncaught exceptions. Wrap the body
in try/catch and reschedule the alarm on failure, otherwise the DO goes
silent permanently.
```

GOOD — 1 line / ~105 chars (70% smaller):

```markdown
- **DO `alarm()` throws** → try/catch + reschedule, else DO silent forever [2026-04-05]
```

## Example File

```markdown
## Cloudflare
- **DO `alarm()` throws** → try/catch + reschedule, else DO silent [2026-04-05]
- **D1 `batch()` >1000 rows** → chunk to 500, silent drop otherwise
- **`request.body` after await** → clone first via `request.clone()`

## Build
- **`wrangler dev` port stuck** → `lsof -ti:8787 | xargs kill -9`
- **`pnpm install` in worker subdir** → run from root, respects workspace

## Auth
- **JWT verify in Workers** → use `jose`, not `jsonwebtoken` (needs Node crypto)
```

## Anti-Patterns

Do NOT write:

- Narrative: `- We discovered that when you use D1 with many rows...`
- Indirection: `- **X** → see docs/x.md for details`
- Filler: `- Remember to always validate input before the database`
- Compound: `- **X and Y** → do A; also B; and C if Z`

## Rules

- **One learning per bullet.** Atomic, never compound.
- **Specific, not general.** Name the API, flag, version, error.
- **Read the file first.** No duplicates. Refine existing bullets in place.
- **Do not remove or edit existing entries** unless the user explicitly asks.
- **Leave old `###` heading-style entries alone** unless doing a cleanup pass.
