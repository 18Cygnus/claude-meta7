# claude-meta7

meta7 packaged as a Claude Code plugin. It includes the agnostic coordinator
prompt and its design/graph docs, plus a live viewer that draws a run's
`.state.graph`.

## Credits

**meta7 was created by [r17x](https://github.com/r17x).** This repo only
packages it for Claude Code and adds the plugin skills and the state-graph
viewer.

- Original meta7 (prompt, setup guide, pipeline simulation):
  [gist r17x/fb5d68381fa4cc4630b42740f72a1225](https://gist.github.com/r17x/fb5d68381fa4cc4630b42740f72a1225)
- Design sin-think docs (DESIGN_THINKING, OPT_DESIGN_GRAPH, OPT_GRAPH_PROTOCOL,
  ECALL_GRAPH_IN_YOUR_AGENTS):
  [gist r17x/90eb2f7be93932b5693753aedb09c01a](https://gist.github.com/r17x/90eb2f7be93932b5693753aedb09c01a)
- Agent-agnostic version used here (the source of `upstream/`):
  [widnyana/dotfiles › agents](https://github.com/widnyana/dotfiles/tree/main/agents)

The exact commits are recorded in `plugins/meta7/upstream/UPSTREAM`.

## What's inside

```
plugins/meta7/
  upstream/          unchanged copies of upstream (see upstream/UPSTREAM)
    meta7.prompt  DESIGN_THINKING.md  OPT_DESIGN_GRAPH.md  OPT_GRAPH_PROTOCOL.md
    ECALL_GRAPH_IN_YOUR_AGENTS.md  meta7-setup.md  meta7.html (pipeline simulation)
  viewer/state-graph.html   live DAG view of a .state.graph
  bin/meta7          claude --system-prompt-file upstream/meta7.prompt [trigger | impl file]
  bin/meta7-view     serves the viewer for this repo's state files on 127.0.0.1
  bin/meta7-setup    symlinks ~/.dotfiles/agents and ~/.local/bin/{meta7,meta7-view}
  skills/run         /meta7:run  EXECUTE [CONTEXT=…] | RESTART | .NN.impl, in this session
  skills/view        /meta7:view [path] [--sim]
examples/.01.state.graph    a spec-format impl run to try the viewer on
sync.sh                     refresh upstream/ from its sources
```

## Install

As a live, user-scope plugin (edits apply on the next session):

```sh
ln -s ~/github/claude-meta7/plugins/meta7 ~/.claude/skills/meta7   # loads as meta7@skills-dir
~/github/claude-meta7/plugins/meta7/bin/meta7-setup
```

Or through the marketplace in this repo, which installs a copy:
`claude plugin marketplace add ~/github/claude-meta7`, then
`claude plugin install meta7@meta7-local`.

`meta7.prompt` reads its docs from `~/.dotfiles/agents/`. `meta7-setup` links
that path to `upstream/`. It never replaces a real file or directory there.

## Use

- **Fresh session, upstream style:** `meta7 EXECUTE CONTEXT=./.harness/ctx/.app.context`,
  `meta7 RESTART`, or `meta7 .harness/impl/.03.impl`. Pass extra claude flags
  after `--`.
- **Inside a session:** `/meta7:run EXECUTE …` or `/meta7:run .harness/impl/.03.impl`.
- **Watch a run:** run `meta7-view` (or `/meta7:view`) in the repo. It finds
  every `*.state.graph` under the impl root (`.harness/meta7.yaml` → `impl:`,
  default `.harness/impl`) and opens the newest one. The page re-reads the file
  every second. Changed nodes and new log lines flash.
  - Use the sidebar to switch files, filter by status (chips), find a node,
    and see a node's fields and status history. Click a log line to jump to its node.
  - Pan by dragging or scrolling. Zoom with Ctrl+scroll or `+`/`-`. `f` fits,
    `s` toggles the sidebar, Esc clears the selection. `#n=<ID>` in the URL
    selects a node.
  - Without the server, open `viewer/state-graph.html` directly. Use **open…**
    (Chromium keeps watching the file) or drop a file on the page.
- **The simulation:** `meta7-view --sim` opens upstream `meta7.html`. Click
  nodes to inject failures and watch retries and back-arcs.

## State file formats the viewer reads

The spec format from meta7.prompt §State File Format:

```
GRAPH demo_runtime
# mode=impl
ICONS  = impl.subgraph(wave="W1", status="pending", model="sonnet", work_dirs=["a"])
GATE_1 = impl.gate(wave="W1", status="pending")
ICONS -> GATE_1
ICONS.status = "done"   commit_sha="1f1a0b4"   # 2026-11-17T09:20:11Z
```

For each node, the last `id.status` line wins. With no `->` lines, nodes are
ranked by their `wave` field instead.

The viewer also reads hand-written run logs loosely (`WAVE 1 -> [A ∥ B]` with
indented `ID … status=done` lines). It shows them as "run log (pre-spec
format)".

## Updating upstream

`./sync.sh` re-fetches `widnyana/dotfiles` (agents/) and the setup gist
`r17x/fb5d68381fa4cc4630b42740f72a1225` into `upstream/`, then shows the git
status. Review the diff and commit.

The files under `upstream/` belong to their authors. This repo only packages them.
