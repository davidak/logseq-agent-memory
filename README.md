# logseq-agent-memory

An agent skill that uses a Logseq graph (`Agent Memory`) as a persistent journal and long-term memory: look things up there first, log finished work, and record anything that had to be researched so the next session finds it immediately.

## One line for your AGENTS.md

Put this line in your global agent instructions file (e.g. `~/.config/opencode/AGENTS.md`, `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md`):

```text
Your journal and memory live in the Logseq graph "Agent Memory" (skill `logseq-agent-memory`): look there first before researching or deciding anything, and document finished work, things you had to look up, and anything you looked for there and did not find once you find it — so you find it there next time.
```

## Install

```sh
# Cross-agent skills directory (OpenCode, Codex, Cursor, Gemini CLI, Copilot, ...)
ln -s ~/code/logseq-agent-memory ~/.agents/skills/logseq-agent-memory

# Claude Code reads its own skills directory
ln -s ~/code/logseq-agent-memory ~/.claude/skills/logseq-agent-memory
```

Then add the line above to each agent's global instruction file (or symlink those files to one canonical file).

## Requirements

- The `logseq` CLI and the `logseq-cli` skill installed.
- A Logseq graph named `Agent Memory`. The skill's Setup section creates/repairs the graph, tags, and properties if missing. To use a different graph name, change it in `SKILL.md`.

## Files

- `SKILL.md` — the skill itself: recall-first loop, finished-work logging, journal sections and tags, setup/repair steps.
- `README.md` — this file.

The folder name matches the `name` in `SKILL.md` (`logseq-agent-memory`), so symlinking the whole repo directory as a skill folder works.
