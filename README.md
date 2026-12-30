# logseq-agent-memory

An agent skill that uses a Logseq graph (`Agent Memory`) as a persistent journal and long-term memory: look things up there first, log finished work, and record anything that had to be researched so the next session finds it immediately.

## One line for your AGENTS.md

Put this line in your global agent instructions file (e.g. `~/.config/opencode/AGENTS.md`, `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md`):

```text
Your journal and memory live in the Logseq graph "Agent Memory" (skill `logseq-agent-memory`): look there first before researching or deciding anything, and document finished work, things you had to look up, and anything you looked for there and did not find once you find it — so you find it there next time.
```

## Manual install

```sh
# Cross-agent skills directory (OpenCode, Codex, Cursor, Gemini CLI, Copilot, ...)
ln -s ~/code/logseq-agent-memory ~/.agents/skills/logseq-agent-memory

# Claude Code reads its own skills directory
ln -s ~/code/logseq-agent-memory ~/.claude/skills/logseq-agent-memory

# Initial setup: create the "Agent Memory" graph + schema (idempotent)
~/code/logseq-agent-memory/setup.sh
```

Then add the line above to each agent's global instruction file (or symlink those files to one canonical file).

## Setup script (`setup.sh`)

`setup.sh` creates the Logseq graph `Agent Memory` and its schema — properties `AgentMemorySchema`, `Area`, `Kind` and tags `Learning`, `Memory` — and adds a first journal entry on a newly created graph. If the graph already exists and is ours (it has the `AgentMemorySchema` marker property), the script only ensures missing schema pieces; it is safe to re-run.

**Safety guard:** if a graph named `Agent Memory` already exists but does **not** have the `AgentMemorySchema` marker property, `setup.sh` stops without changing anything, because that graph may be a random graph of yours. Rename that existing graph (for example in the Logseq app), then run setup again manually.

The graph name is fixed to `Agent Memory`. If you want a different name, fork this repository and change the name in `setup.sh` and `SKILL.md`.

## For AI agents: install and set up

Follow these steps when asked to install `logseq-agent-memory`:

1. **Get the files** into `~/code/logseq-agent-memory` (clone the repo or copy this folder there; do not overwrite an existing checkout the user already has).
2. **Symlink the skill** (create parent directories if needed, never overwrite unrelated files):
   - `ln -s ~/code/logseq-agent-memory ~/.agents/skills/logseq-agent-memory`
   - for Claude Code additionally: `ln -s ~/code/logseq-agent-memory ~/.claude/skills/logseq-agent-memory`
3. **Add the instruction line** from "One line for your AGENTS.md" above to the user's global agent instruction file(s) for the agents they use (paths listed above; if those files are symlinks to a canonical file, edit the canonical file). Do not duplicate the line if it is already present.
4. **Run setup:** `~/code/logseq-agent-memory/setup.sh`
   - Requires the `logseq` CLI and the `logseq-cli` skill; if `logseq` is missing, report that instead of continuing.
   - If setup exits because a graph named `Agent Memory` exists without the `AgentMemorySchema` marker property: **do not modify that graph and do not try to force the setup.** Tell the user they need to rename that existing graph (or fork the repo to use another name), then re-run `setup.sh` after they do.
5. **Confirm** the setup output and report what was linked, edited, and created.

Short prompt to hand to an agent:

> Install the `logseq-agent-memory` skill from this repo by following its "For AI agents: install and set up" section, then confirm that setup succeeded. If setup refuses because the graph already exists, stop and report it to me instead of changing that graph.

## Requirements

- The `logseq` CLI and the `logseq-cli` skill installed.
- A Logseq graph named `Agent Memory` (created by `setup.sh`). For a different graph name, fork this repo and change it in `setup.sh` and `SKILL.md`.

## Files

- `SKILL.md` — the skill itself: recall-first loop, finished-work logging, journal sections and tags, setup/repair notes.
- `setup.sh` — safe, idempotent initial setup for the graph and its schema.
- `README.md` — this file.

The folder name matches the `name` in `SKILL.md` (`logseq-agent-memory`), so symlinking the whole repo directory as a skill folder works.
