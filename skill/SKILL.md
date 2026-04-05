---
name: project-learnings
description: Append a learning to the project's docs/learnings.md file.
---

# Project Learnings

Record a learning so it persists across sessions. Learnings are injected
into every prompt via a hook, so Claude always sees them.

## When to Use

- After fixing a non-obvious bug
- After discovering a project-specific quirk or gotcha
- After a user correction ("no, do it this way")
- After finding a workaround for a library or API limitation
- When a pattern should be remembered for future sessions

## How It Works

1. The user describes the learning (or you extract one from the session).
2. Append it to `docs/learnings.md` in the project root.
3. A hook injects this file into every prompt automatically.

## Format

Append each learning as a new entry at the end of `docs/learnings.md`:

```markdown
### <short title>
**Date:** YYYY-MM-DD
**Context:** <when this applies>

<the actual learning — 1-3 sentences, specific and actionable>
```

## Rules

- One learning per entry. Atomic, not compound.
- Be specific. "D1 batch inserts fail silently over 1000 rows" not "be careful with D1."
- Include the context/trigger so it's clear when the learning applies.
- Do not duplicate an existing entry. Read the file first.
- Do not remove or edit existing entries unless the user explicitly asks.
- Keep entries short. If it needs more than 3 sentences, it belongs in project docs, not learnings.

## Example

```markdown
### Durable Object alarm() needs explicit error handling
**Date:** 2026-04-05
**Context:** When using DO alarms in Cloudflare Workflows

The alarm() handler does not retry on uncaught exceptions. Wrap the body
in try/catch and reschedule the alarm on failure, otherwise the DO goes
silent permanently.
```
