---
name: logseq-agent-memory
description: Persistent journal and long-term memory in the Logseq graph "Agent Memory" via the logseq CLI. Look there first before researching or deciding; record finished work, things you had to look up, learnings, and things to remember. Use at task start, after finishing a task, after looking something up, or when asked to "log this", "log today", or "what do I remember about ...".
---

# Logseq Agent Memory

The Logseq graph **Agent Memory** is this agent's journal (dated pages) and memory.

- The Examples cover routine logging; load the `logseq-cli` skill when a command is unclear or you need other operations. Always pass `--graph "Agent Memory"` and `--output json`.
- Assume the graph exists and is ready. Never check, create, or repair it. If a command fails because the graph does not exist, tell the user to run `setup.sh` from this skill folder — don't run it yourself.

## Core loop

1. Before researching or deciding, check memory for the exact names in the task: tools, libraries, commands, projects, concepts, error messages. If a page exists for one, read that page and the blocks linking to it for earlier findings, decisions, commands, and gotchas:

   ```sh
   logseq show --graph "Agent Memory" --page "Name" --linked-references true --ref-id-footer false
   ```

   If that isn't enough, search page names, then blocks, for those specific terms:

   ```sh
   logseq search page --graph "Agent Memory" --content "keyword" --output json
   logseq search block --graph "Agent Memory" --content "keyword" --output json
   ```

   Read other relevant hits with `logseq show --graph "Agent Memory" --id <id>`. If memory answers it, use it and cite where it came from.
2. Document what you find — especially if memory lacked it — or finish (below).
3. Verify writes (returned id / `show`).

## What goes where

- **Today's journal** — today's work and anything found today, appended as top-level blocks in chronological order as things happen (no section headings):
  - Plain bullet: work done and outcome
  - Tag `Learning`: what you learned or found today
  - Tag `Memory`: facts, preferences, decisions from today
  - Task (`upsert task`): open follow-ups
- **Pages** — link topics, concepts and things (e.g. software tools used) with `[[Page Name]]`. Durable info for the long term (e.g. what a tool does) goes on its page.

## Style

- Brief impersonal work-log notes for the high-level work done: no "Today" or "I", lead with the action or subject, and make sense out of context (search, linked references).
- Work entries: headline bullet first; child bullets for details only if they could matter later (commands, paths, gotchas); skip routine details.
- `Learning`/`Memory`: separate tagged blocks for information that could matter later.

## Rules

- 1–5 bullets per entry; one idea per block.
- Link the source of each piece of information (URL, doc, file, `[[Page]]`).
- Write only observed facts; no chatter, secrets, or credentials.
- Update existing blocks in place (`upsert block --id <id>`) only on today's journal or other pages — never change older journal pages; don't duplicate.

## Examples

```sh
# Work done (no target = today's journal, appended in order)
logseq upsert block --graph "Agent Memory" --content 'Created [[Agent Memory]] graph; verified with `graph info`' --output json

# Learning from today
logseq upsert block --graph "Agent Memory" --content 'Found the repo uses pnpm instead of npm' --update-tags '["Learning"]' --output json

# Memory from today
logseq upsert block --graph "Agent Memory" --content 'User prefers Logseq entries as block trees' --update-tags '["Memory"]' --output json

# Durable info about a tool/topic -> its page
logseq upsert block --graph "Agent Memory" --target-page "Logseq CLI" --content '`graph create` returns before init completes; verify with `graph info`' --update-tags '["Learning"]' --output json

# Follow-up task (no target = today's journal)
logseq upsert task --graph "Agent Memory" --content 'Review memory dashboard' --status todo --scheduled "2026-12-31T09:00:00.000Z" --output json
```

`upsert task` has no `--target-id`; omit the target to add it to today's journal.
