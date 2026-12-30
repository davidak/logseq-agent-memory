---
name: logseq-agent-memory
description: Persistent journal and long-term memory in the Logseq graph "Agent Memory" (via the logseq CLI). Look there first before researching or deciding anything, and record finished work, things you had to look up, learnings, and things to remember as you go. Use at task start, after finishing a task (PR, feature, research answer, decision), after looking something up, or when asked to "log this", "log today", or "what do I remember about ...".
---

# Logseq Agent Memory

## Overview

- The Logseq graph **Agent Memory** is this agent's journal and long-term memory:
  - **Journal** = dated journal pages: what happened today, in order.
  - **Memory** = durable, queryable knowledge: `#Learning` (how-to, lookups, gotchas) and `#Memory` (facts, preferences, decisions).
- Requires the `logseq` CLI; load the `logseq-cli` skill before running `logseq` commands.
- Always pass `--graph "Agent Memory"` (use another graph name only if the user says so).

## Core loop (every task)

1. **Look here first.** Before researching (docs, web, code search) or deciding anything, check memory:

   ```sh
   logseq search block --graph "Agent Memory" --content "keyword" --output json
   logseq query --graph "Agent Memory" --query '[:find (pull ?b [:db/id :block/title]) :where [?b :block/tags ?t] [?t :block/title "Memory"]]' --output json
   logseq query --graph "Agent Memory" --query '[:find (pull ?b [:db/id :block/title]) :where [?b :block/tags ?t] [?t :block/title "Learning"]]' --output json
   ```

   Inspect relevant hits with `logseq show --graph "Agent Memory" --id <id>`. If memory answers the question, use it and mention where it came from (block id or journal date).

2. **Gap found? Fill it when you find the answer.** If you looked in memory first and the needed information was not there, and you then find it elsewhere (docs, web, code, experiment), document it as soon as you have it as a `Learning` or `Memory` block. That exact gap is what the next session will look for first.

3. **Log finished work.** When a task is done — PR created/merged, feature implemented, question researched, decision made, or when the user says "log this" — append an entry to today's journal (below).

4. **Verify.** Confirm the write (returned id / read it back with `show`). If something changes later, update the existing block (`logseq upsert block --graph "Agent Memory" --id <id> --content '...'`) rather than adding a duplicate.

## Log finished work

Entries live on **today's journal page**. The sections are top-level blocks on that page:

| Section | Content | Form |
|---|---|---|
| `**Did**` | what was done and the outcome, with key specifics (command, path, PR/URL, version) | plain child bullets |
| `**Learned**` | durable know-how, especially things you had to look up | child bullets tagged `Learning`, property `Area` |
| `**Remember**` | durable facts, preferences, decisions | child bullets tagged `Memory`, property `Kind` |
| `**Follow-ups**` | anything left open | real tasks |

Rules:

- 1–5 bullets per task; one idea per block; self-contained wording (future sessions have none of today's context).
- Link entities with `[[Page Name]]` so linked references collect related entries.
- Only durable, reusable information — no routine chatter, no secrets/credentials/tokens.
- Search first: if an existing `Memory`/`Learning` block already covers it, update that block instead of duplicating.

Recipe:

```sh
# 1. Find today's journal page (title + id)
logseq query --graph "Agent Memory" --query '[:find (pull ?p [:db/id :block/title]) . :in $ ?day :where [?p :block/journal-day ?day]]' --inputs '[:today]' --output json

# 2. List its blocks to find (or see missing) the sections
logseq show --graph "Agent Memory" --id <journal-page-id> --ref-id-footer true

# 3. Create a missing section on today's journal (no --target-page = current journal)
logseq upsert block --graph "Agent Memory" --content '**Did**' --output json   # -> section id

# 4. Append a bullet under a section
logseq upsert block --graph "Agent Memory" --target-id <section-id> --pos last-child \
  --content 'Created [[Agent Memory]] graph via CLI; verified with `graph info`' --output json

# 5. Tagged learning (one per block)
logseq upsert block --graph "Agent Memory" --target-id <learned-section-id> --pos last-child \
  --content '`logseq graph create` returns before init completes; verify with `graph info`' \
  --update-tags '["Learning"]' --update-properties '{:Area "tool"}' --output json

# 6. Durable memory
logseq upsert block --graph "Agent Memory" --target-id <remember-section-id> --pos last-child \
  --content 'User prefers Logseq entries as block trees, not one long block' \
  --update-tags '["Memory"]' --update-properties '{:Kind "preference"}' --output json

# 7. Open follow-up as a task (no target = today's journal)
logseq upsert task --graph "Agent Memory" --content 'Review memory dashboard' --status todo --scheduled "2026-12-31T09:00:00.000Z" --output json
```

Notes:

- `upsert task` only supports `--target-page`, not `--target-id`/`--pos` — create tasks without a target (they land on today's journal) or with `--target-page "<journal title>"`.
- If today's journal has no page yet, creating the first block without a target creates it.

## Setup / repair (only if needed)

Check first and create only what is missing:

```sh
logseq graph list
logseq list tag --graph "Agent Memory"
logseq list property --graph "Agent Memory"
```

```sh
logseq graph create --graph "Agent Memory"
logseq upsert property --graph "Agent Memory" --name Area --type default --cardinality one
logseq upsert property --graph "Agent Memory" --name Kind --type default --cardinality one
logseq upsert tag --graph "Agent Memory" --name Learning --add-properties '["Area"]'
logseq upsert tag --graph "Agent Memory" --name Memory --add-properties '["Kind"]'
```

If the graph had to be created, add a first journal entry noting that "Agent Memory" became the agent's journal.

## Notes and conventions

- Properties can be addressed by name in EDN (`{:Area "tool"}`, `{:Kind "preference"}`). Do not hardcode internal idents (`user.property/Area-xxxx`) — they contain random suffixes per graph.
- Suggested `Area` values: `tool`, `process`, `domain`, `codebase`. Suggested `Kind` values: `preference`, `decision`, `fact`.
- Prefer `--output json` when parsing results.
- Never invent content that was not observed; write what happened, not what you assume.
