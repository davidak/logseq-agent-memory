---
name: logseq-agent-memory
description: Persistent journal and long-term memory in the Logseq graph "Agent Memory" via the logseq CLI. Look there first before researching or deciding; record finished work, things you had to look up, learnings, and things to remember. Use at task start, after finishing a task, after looking something up, or when asked to "log this", "log today", or "what do I remember about ...".
---

# Logseq Agent Memory

The Logseq graph **Agent Memory** is this agent's journal (dated pages: what happened) and memory (`#Learning` = how-to, lookups, gotchas; `#Memory` = facts, preferences, decisions).

- Load the `logseq-cli` skill before running `logseq` commands; always pass `--graph "Agent Memory"` and `--output json`.
- Assume the graph exists and is ready. Never check, create, or repair it. If a command fails because the graph does not exist, tell the user to run `setup.sh` from this skill folder — do not run it yourself.

## Core loop

1. **Look here first.** Before researching or deciding, search memory and read relevant hits (`logseq show --graph "Agent Memory" --id <id>`):

   ```sh
   logseq search block --graph "Agent Memory" --content "keyword" --output json
   logseq query --graph "Agent Memory" --query '[:find (pull ?b [:db/id :block/title]) :where [?b :block/tags ?t] [?t :block/title "Memory"]]' --output json
   logseq query --graph "Agent Memory" --query '[:find (pull ?b [:db/id :block/title]) :where [?b :block/tags ?t] [?t :block/title "Learning"]]' --output json
   ```

   If memory answers it, use it and mention where it came from.
2. **Gap found?** If memory lacked the needed info and you found it elsewhere, document it right away as a `Learning` or `Memory` block so the next session finds it here first.
3. **Finished work?** Log it on today's journal (below).
4. **Verify** writes; if something changes, update the existing block (`upsert block --id <id> --content '...'`) instead of duplicating.

## Log finished work

Today's journal page has top-level section blocks; create a missing one once per day, then append bullets as its children:

- `**Did**` — what was done and outcome, with key specifics (command, path, PR/URL, version); plain bullets
- `**Learned**` — durable know-how, especially lookups; tag `Learning`, property `Area`
- `**Remember**` — durable facts, preferences, decisions; tag `Memory`, property `Kind`
- `**Follow-ups**` — open items as real tasks

Rules: 1–5 bullets per task; one idea per block; self-contained wording; link entities with `[[Page Name]]`; no chatter, no secrets; search first and update existing blocks instead of duplicating.

```sh
# Find today's journal page id, then its blocks/sections
logseq query --graph "Agent Memory" --query '[:find (pull ?p [:db/id :block/title]) . :in $ ?day :where [?p :block/journal-day ?day]]' --inputs '[:today]' --output json
logseq show --graph "Agent Memory" --id <page-id> --ref-id-footer true

# Missing section (no target = today's journal) -> section id
logseq upsert block --graph "Agent Memory" --content '**Did**' --output json

# Bullet under a section
logseq upsert block --graph "Agent Memory" --target-id <section-id> --pos last-child \
  --content 'Created [[Agent Memory]] graph; verified with `graph info`' --output json

# Tagged learning / memory (one per block)
logseq upsert block --graph "Agent Memory" --target-id <learned-id> --pos last-child \
  --content '`logseq graph create` returns before init completes; verify with `graph info`' \
  --update-tags '["Learning"]' --update-properties '{:Area "tool"}' --output json
logseq upsert block --graph "Agent Memory" --target-id <remember-id> --pos last-child \
  --content 'User prefers Logseq entries as block trees' \
  --update-tags '["Memory"]' --update-properties '{:Kind "preference"}' --output json

# Follow-up task (no target = today's journal)
logseq upsert task --graph "Agent Memory" --content 'Review memory dashboard' --status todo --scheduled "2026-12-31T09:00:00.000Z" --output json
```

`upsert task` takes `--target-page` only (no `--target-id`/`--pos`).

## Notes

- Address properties by name (`{:Area "tool"}`, `{:Kind "preference"}`); never hardcode idents with random suffixes.
- `Area`: `tool`, `process`, `domain`, `codebase`. `Kind`: `preference`, `decision`, `fact`.
- Write only observed facts; never invent content.
