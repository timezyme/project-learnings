# project-learnings

Persistent learnings for Claude Code that actually get applied.

Record what you learn during sessions. A hook injects those learnings into
every prompt so Claude never forgets. Install into any project, project-level,
version-controlled.

## Why

Claude Code skills like ECC's continuous-learning-v2 capture patterns but
never inject them back into context. Learnings sit on disk, ignored. The same
mistakes repeat across sessions.

This tool closes the loop. Learnings are stored in a plain markdown file and
injected via hooks on every session start and every prompt.

## What it installs

```
your-project/
  docs/learnings.md                        # the learnings file (version-controlled)
  .claude/skills/project-learnings/SKILL.md  # skill to append new learnings
  .claude/hooks/read-learnings.js            # hook that injects learnings
  .claude/settings.local.json                # hook registration (merged, not overwritten)
  CLAUDE.md                                  # reference appended
```

## Install

Requires: Node.js, Git, Claude Code.

```bash
# Clone once
git clone https://github.com/timezyme/project-learnings.git ~/project-learnings

# Install into any project
cd /path/to/your-project
bash ~/project-learnings/install.sh
```

Restart your Claude Code session to activate.

The install is idempotent. Running it again won't duplicate hooks or
CLAUDE.md sections.

## Usage

### Recording a learning

During a session, tell Claude to record a learning or invoke the skill:

```
/project-learnings
```

Claude appends an entry to `docs/learnings.md`:

```markdown
### Durable Object alarm() needs explicit error handling
**Date:** 2026-04-05
**Context:** When using DO alarms in Cloudflare Workflows

The alarm() handler does not retry on uncaught exceptions. Wrap the body
in try/catch and reschedule the alarm on failure, otherwise the DO goes
silent permanently.
```

### How learnings get applied

Two hooks fire automatically:

- **SessionStart** -- loads learnings when you open a session
- **UserPromptSubmit** -- refreshes on every prompt (picks up mid-session additions)

The hook reads `docs/learnings.md` and injects its content via
`additionalContext`. Claude sees the learnings before responding to every
prompt.

### Managing learnings

Learnings are a plain markdown file. Edit it directly:

- Add entries manually
- Delete stale entries
- Reorganize by topic
- Commit and push with your code

## Limits

The hook caps injection at 32 KB. If `docs/learnings.md` grows past that,
it truncates and logs a warning to stderr. If your learnings file is getting
large, prune old entries or split by topic into project docs.

## How it works

```
You work in Claude Code
       |
       | discover a pattern, gotcha, or workaround
       v
/project-learnings skill appends to docs/learnings.md
       |
       | next prompt (or next session)
       v
read-learnings.js hook reads the file
       |
       | injects via additionalContext
       v
Claude sees all learnings before responding
```

## Uninstall

Remove from a project:

```bash
rm -rf .claude/skills/project-learnings .claude/hooks/read-learnings.js
# Remove the hook entries from .claude/settings.local.json (id: "project-learnings:inject")
# Remove the "## Learnings" section from CLAUDE.md
# Optionally delete docs/learnings.md
```

## License

MIT
