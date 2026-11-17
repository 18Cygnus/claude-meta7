#!/usr/bin/env bash
# Refresh plugins/meta7/upstream/ from upstream and show what changed.
#   agnostic agents : github.com/widnyana/dotfiles (agents/)
#   setup + html    : gist r17x/fb5d68381fa4cc4630b42740f72a1225
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
up=$here/plugins/meta7/upstream
work=${XDG_CACHE_HOME:-$HOME/.cache}/claude-meta7-sync
rm -rf "$work"; mkdir -p "$work"
git clone -q --depth 1 https://github.com/widnyana/dotfiles.git "$work/dotfiles"
git clone -q --depth 1 https://gist.github.com/r17x/fb5d68381fa4cc4630b42740f72a1225.git "$work/setup"
cp "$work"/dotfiles/agents/{meta7.prompt,DESIGN_THINKING.md,OPT_DESIGN_GRAPH.md,OPT_GRAPH_PROTOCOL.md,ECALL_GRAPH_IN_YOUR_AGENTS.md} "$up/"
cp "$work"/setup/{meta7.html,meta7-setup.md} "$up/"
{
  echo "agents (agnostic): https://github.com/widnyana/dotfiles/tree/main/agents @ $(git -C "$work/dotfiles" rev-parse --short HEAD)"
  echo "setup + simulation: https://gist.github.com/r17x/fb5d68381fa4cc4630b42740f72a1225 @ $(git -C "$work/setup" rev-parse --short HEAD)"
  echo "un-agnostic docs (not copied): https://gist.github.com/r17x/90eb2f7be93932b5693753aedb09c01a"
  echo "fetched: $(date -u +%FT%TZ)"
} > "$up/UPSTREAM"
rm -rf "$work"
git -C "$here" status --short -- plugins/meta7/upstream
