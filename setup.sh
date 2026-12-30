#!/usr/bin/env bash
# Initial setup for logseq-agent-memory.
# Creates the Logseq graph "Agent Memory" and its schema (marker property
# AgentMemorySchema, Area/Kind properties, Learning/Memory tags), or completes
# missing schema pieces if our graph already exists. Safe to re-run.
#
# Safety guard: if a graph named "Agent Memory" already exists but does NOT
# have the AgentMemorySchema marker property, stop without changing anything
# (it may be a random user graph).

set -euo pipefail

GRAPH="Agent Memory"
MARKER_PROPERTY="AgentMemorySchema"

die() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

if [ "$#" -gt 0 ]; then
  die "this script takes no arguments. The graph name is fixed to \"Agent Memory\"; fork this repo and change the name in setup.sh and SKILL.md if you need another one."
fi

command -v logseq >/dev/null 2>&1 || die "the 'logseq' CLI is not on PATH. Install it first (and the logseq-cli skill)."

graph_exists() {
  logseq graph list 2>/dev/null | grep -Fxq -e "$GRAPH"
}

has_marker_property() {
  logseq list property --graph "$GRAPH" --output json 2>/dev/null \
    | grep -Eq '"block/title"[[:space:]]*:[[:space:]]*"AgentMemorySchema"'
}

created=0

if graph_exists; then
  if has_marker_property; then
    echo "Graph \"$GRAPH\" already exists and is managed by logseq-agent-memory. Ensuring schema..."
  else
    cat >&2 <<'EOF'
Error: a Logseq graph named "Agent Memory" already exists, but it does not have
the marker property "AgentMemorySchema" that logseq-agent-memory creates. This
script will not touch it because it may be one of your own graphs.

Rename that existing graph (for example in the Logseq app), then run setup
again:

    ./setup.sh
EOF
    exit 1
  fi
else
  echo "Creating Logseq graph \"$GRAPH\"..."
  logseq graph create --graph "$GRAPH" --output json >/dev/null
  created=1

  # Create the marker before anything else, so even an interrupted setup is
  # recognizable as ours on the next run.
  logseq upsert property --graph "$GRAPH" --name "$MARKER_PROPERTY" --type default --cardinality one >/dev/null
fi

echo "Ensuring schema (properties: $MARKER_PROPERTY, Area, Kind; tags: Learning, Memory)..."
logseq upsert property --graph "$GRAPH" --name "$MARKER_PROPERTY" --type default --cardinality one >/dev/null
logseq upsert property --graph "$GRAPH" --name Area --type default --cardinality one >/dev/null
logseq upsert property --graph "$GRAPH" --name Kind --type default --cardinality one >/dev/null
logseq upsert tag --graph "$GRAPH" --name Learning --add-properties '["Area"]' >/dev/null
logseq upsert tag --graph "$GRAPH" --name Memory --add-properties '["Kind"]' >/dev/null

if [ "$created" = "1" ]; then
  echo "Adding first journal entry..."
  logseq upsert block --graph "$GRAPH" \
    --content "Initialized the \"$GRAPH\" journal and memory schema (setup.sh)." >/dev/null
fi

cat <<'EOF'

Done. Graph "Agent Memory" is ready as the agent journal and memory.

Next steps for manual setup:
  1. Symlink this folder as a skill (e.g. ~/.agents/skills/logseq-agent-memory).
  2. Add the one-line instruction from README.md to your global agent
     instructions file.
EOF
