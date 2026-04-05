#!/usr/bin/env bash
set -euo pipefail

# install.sh
#
# Installs project-learnings into the current project.
#
# What it does:
#   1. Creates docs/learnings.md if it doesn't exist
#   2. Copies the skill to .claude/skills/project-learnings/
#   3. Copies the hook script to .claude/hooks/
#   4. Registers SessionStart + UserPromptSubmit hooks in .claude/settings.local.json
#   5. Adds a reference to docs/learnings.md in CLAUDE.md
#
# Usage: Run from any project root:
#   bash /path/to/project-learnings/install.sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(pwd)"

# --- Preflight ---
if ! command -v node &>/dev/null; then
  echo "ERROR: node is required but not found in PATH" >&2
  exit 1
fi

echo "Installing project-learnings into: $PROJECT_ROOT"

# --- 1. Create docs/learnings.md ---
mkdir -p "$PROJECT_ROOT/docs"
if [ ! -f "$PROJECT_ROOT/docs/learnings.md" ]; then
  cat > "$PROJECT_ROOT/docs/learnings.md" << 'TEMPLATE'
# Project Learnings

Persistent knowledge captured across sessions. Injected into every prompt
automatically via hook. Add new entries at the end.

TEMPLATE
  echo "  Created docs/learnings.md"
else
  echo "  docs/learnings.md already exists, skipping"
fi

# --- 2. Copy skill ---
mkdir -p "$PROJECT_ROOT/.claude/skills/project-learnings"
if [ ! -f "$PROJECT_ROOT/.claude/skills/project-learnings/SKILL.md" ]; then
  cp "$SCRIPT_DIR/skill/SKILL.md" "$PROJECT_ROOT/.claude/skills/project-learnings/SKILL.md"
  echo "  Installed skill to .claude/skills/project-learnings/"
else
  echo "  Skill already exists, skipping (delete manually to reinstall)"
fi

# --- 3. Copy hook script ---
mkdir -p "$PROJECT_ROOT/.claude/hooks"
cp "$SCRIPT_DIR/hooks/read-learnings.js" "$PROJECT_ROOT/.claude/hooks/read-learnings.js"
echo "  Installed hook to .claude/hooks/read-learnings.js"

# --- 4. Register hooks in .claude/settings.local.json ---
SETTINGS="$PROJECT_ROOT/.claude/settings.local.json"

if [ ! -f "$SETTINGS" ]; then
  echo '{}' > "$SETTINGS"
fi

# Use node to safely merge hooks into existing settings
node -e "
const fs = require('fs');
const settingsPath = process.argv[1];

let settings;
try {
  settings = JSON.parse(fs.readFileSync(settingsPath, 'utf8'));
} catch (e) {
  process.stderr.write('[project-learnings] settings.local.json is not valid JSON: ' + e.message + '\n');
  process.stderr.write('[project-learnings] Fix the file manually, then run install again.\n');
  process.exit(1);
}

if (!settings.hooks) settings.hooks = {};

const HOOK_ID = 'project-learnings:inject';

function makeHookEntry() {
  return {
    id: HOOK_ID,
    matcher: '*',
    hooks: [{
      type: 'command',
      command: 'node \".claude/hooks/read-learnings.js\"',
      timeout: 5
    }],
    description: 'Inject project learnings into context'
  };
}

// Add to SessionStart
if (!settings.hooks.SessionStart) settings.hooks.SessionStart = [];
if (!settings.hooks.SessionStart.some(h => h.id === HOOK_ID)) {
  settings.hooks.SessionStart.push(makeHookEntry());
}

// Add to UserPromptSubmit
if (!settings.hooks.UserPromptSubmit) settings.hooks.UserPromptSubmit = [];
if (!settings.hooks.UserPromptSubmit.some(h => h.id === HOOK_ID)) {
  settings.hooks.UserPromptSubmit.push(makeHookEntry());
}

fs.writeFileSync(settingsPath, JSON.stringify(settings, null, 2) + '\n');
" "$SETTINGS"

echo "  Registered hooks in .claude/settings.local.json"

# --- 5. Add reference to CLAUDE.md ---
CLAUDE_MD="$PROJECT_ROOT/CLAUDE.md"

if ! grep -q "docs/learnings.md" "$CLAUDE_MD" 2>/dev/null; then
  cat >> "$CLAUDE_MD" << 'BLOCK'

## Learnings

This project uses persistent learnings captured across sessions.
See `docs/learnings.md` for project-specific knowledge that applies to all work.

When you discover a non-obvious pattern, gotcha, or workaround, use the
`/project-learnings` skill to record it. Learnings are automatically
injected into every prompt via hook.
BLOCK
  echo "  Added learnings reference to CLAUDE.md"
else
  echo "  CLAUDE.md already references learnings, skipping"
fi

echo ""
echo "Done. Restart your Claude Code session to activate."
