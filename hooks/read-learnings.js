#!/usr/bin/env node
'use strict';

/**
 * read-learnings.js
 *
 * Hook: SessionStart + UserPromptSubmit
 *
 * Reads docs/learnings.md from the current project and injects
 * its content into the conversation via additionalContext.
 *
 * Fires on both SessionStart (initial load) and UserPromptSubmit
 * (refresh on every prompt, picks up mid-session additions).
 *
 * Input:  JSON on stdin with { cwd, hook_event_name, ... }
 * Output: JSON to stdout with hookSpecificOutput.additionalContext
 *         or empty output if no learnings file exists.
 */

const fs = require('fs');
const path = require('path');

const MAX_BYTES = 32 * 1024; // 32 KB ceiling to protect context budget

function main() {
  let cwd;
  let hookEventName = 'UserPromptSubmit';

  try {
    const raw = fs.readFileSync(0, 'utf8');
    const input = JSON.parse(raw);
    cwd = input.cwd && path.isAbsolute(input.cwd) ? input.cwd : process.cwd();
    hookEventName = input.hook_event_name || hookEventName;
  } catch {
    cwd = process.cwd();
  }

  const learningsPath = path.join(cwd, 'docs', 'learnings.md');

  if (!fs.existsSync(learningsPath)) {
    return;
  }

  let content;
  try {
    content = fs.readFileSync(learningsPath, 'utf8').trim();
  } catch {
    return;
  }

  if (!content) {
    return;
  }

  if (Buffer.byteLength(content, 'utf8') > MAX_BYTES) {
    process.stderr.write('[read-learnings] docs/learnings.md exceeds 32 KB; truncating\n');
    content = content.substring(0, MAX_BYTES);
  }

  const payload = JSON.stringify({
    hookSpecificOutput: {
      hookEventName,
      additionalContext: content
    }
  });

  process.stdout.on('error', () => {});
  process.stdout.write(payload);
}

main();
