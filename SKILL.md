---
name: logseq-agent-memory
description: Persistent journal and long-term memory in the Logseq graph "Agent Memory" via the logseq CLI. Look there first before researching or deciding; record useful work, discoveries, learnings and durable information. Use at task start, after finishing work or research, or when asked to "log this", "log today" or "what do I remember about ...".
---

# Logseq Agent Memory

The Logseq graph `Agent Memory` is this agent's chronological journal and long-term memory.

- Always pass `--graph "Agent Memory"` and `--output json`. Load the `logseq-cli` skill for command details or other operations.
- Assume the graph exists and is ready. Never check, create or repair it. If missing, tell the user to run `setup.sh` from this skill's folder.

## Core workflow

1. **Retrieve:** Before researching or deciding, identify relevant topics. Read each topic page and its linked references. If insufficient, search page names, then block contents using specific terms. Read relevant hits by ID. Stop when you have enough information. If memory answers the question, use it and cite its source.

   ```sh
   logseq show --graph "Agent Memory" --page "Name" --linked-references true --ref-id-footer false
   logseq search page --graph "Agent Memory" --content "keyword" --output json
   logseq search block --graph "Agent Memory" --content "keyword" --output json
   logseq show --graph "Agent Memory" --id <id> --ref-id-footer false
   ```

2. **Document:** Record useful work, discoveries and durable knowledge (see below). Skip routine or temporary information. If nothing is worth remembering, finish without writing.

3. **Confirm:** A successful CLI response without errors confirms a write. Don't read back every write. Verify failed, ambiguous or consequential operations and important metadata. Never blindly retry a potentially successful write.

## What goes where

- **Today's journal:** Work and discoveries from today, appended as top-level blocks in chronological order. No section headings.
  - Plain bullet: completed work and outcome.
  - `Learning` tag: knowledge acquired or discoveries.
  - `Memory` tag: durable facts, preferences and decisions.
  - Task (`upsert task`): unfinished actionable work only.
- **Topic pages:** Durable knowledge about topics, tools and projects. Link using `[[Page Name]]`. Record reusable knowledge on its topic page, even if the discovery is also in today's journal.

## Style and rules

- Brief, impersonal and understandable out of context. No "I" or "Today"; lead with action or subject.
- 1–5 bullets per entry, one idea per block. Work entries: headline first, child bullets only for useful details (commands, paths, gotchas).
- Separate `Learning` and `Memory` blocks. Link original sources (URL, documentation, file or `[[Page]]`).
- Record observed facts, not assumptions. Never store secrets or credentials.
- Search before creating; update existing blocks in place (`upsert block --id <id>`), never duplicate.
- Never modify or delete entries on older journal pages. Preserve historical information; record corrections and new evidence in current entries.
- Don't create tasks for completed work, general ideas or information worth remembering. Tasks without a target belong to today's journal.

## Examples

```sh
# Completed work (no target = today's journal)
logseq upsert block --graph "Agent Memory" --content 'Created [[Agent Memory]] graph' --output json

# Learning
logseq upsert block --graph "Agent Memory" --content 'Found the repo uses pnpm instead of npm' --update-tags '["Learning"]' --output json

# Durable memory
logseq upsert block --graph "Agent Memory" --content 'User prefers Logseq entries as block trees' --update-tags '["Memory"]' --output json

# Durable topic knowledge
logseq upsert block --graph "Agent Memory" --target-page "Logseq CLI" --content '`graph create` returns before initialization completes' --update-tags '["Learning"]' --output json

# Unfinished follow-up
logseq upsert task --graph "Agent Memory" --content 'Review memory dashboard' --status todo --scheduled "2026-12-31T09:00:00.000Z" --output json
```

`upsert task` has no `--target-id`; omit it to add the task to today's journal.