---
name: run
description: Run the meta7 coordinator in this session — "EXECUTE", "EXECUTE CONTEXT=<path> [payload]", "RESTART", or an implementation file (.harness/impl/.NN.impl). Use when the user says meta7, EXECUTE/RESTART, "run .NN.impl", or asks to design/plan/implement something with meta7 waves, its state graph, DESIGN_THINKING or OPT_DESIGN_GRAPH.
argument-hint: "EXECUTE [CONTEXT=path] [payload] | RESTART | path/to/.NN.impl"
---

# meta7 coordinator

The plugin root is `${CLAUDE_PLUGIN_ROOT}` (two levels above this file's
base directory if that variable shows unexpanded). Its `upstream/` holds the
agnostic meta7 files, unchanged from upstream (see `upstream/UPSTREAM`):

| file | what it is |
|---|---|
| `upstream/meta7.prompt` | the coordinator's rules: modes, waves, gates, state file, impl prompt |
| `upstream/DESIGN_THINKING.md` | design method the design/surface nodes follow |
| `upstream/OPT_DESIGN_GRAPH.md` | design-graph framework (§ numbers the prompt cites) |
| `upstream/OPT_GRAPH_PROTOCOL.md` | graph protocol |
| `upstream/ECALL_GRAPH_IN_YOUR_AGENTS.md` | call-graph output format |
| `upstream/meta7-setup.md` | the human setup guide (workspace, context file, triggers) |
| `upstream/meta7.html` | interactive simulation of the pipeline (not a viewer) |

The prompt cites its docs as `~/.dotfiles/agents/…`. If
`~/.dotfiles/agents/meta7.prompt` doesn't exist, run
`${CLAUDE_PLUGIN_ROOT}/bin/meta7-setup` first (it only creates symlinks).

## Steps

1. **Read `upstream/meta7.prompt` completely** before acting (about 2,800
   lines: read it in parts of ~700 lines). It is written as a system prompt;
   in this session treat it as the rules for this run. Read the docs it points
   a node at when you brief that node.
2. Treat `$ARGUMENTS` as the trigger message (Step 0a). Empty means plain
   `EXECUTE`. A path to an existing `.NN.impl` means impl mode: its text is
   the trigger.
3. Map its "spawn an agent with a complete subgraph" to this session's tools:
   the Agent tool per node, or the Workflow tool when the user opted into
   workflows. Briefs carry the node's whole subgraph, since agents see nothing
   else. Model roles: follow the user's saved preferences when they have any;
   otherwise the prompt's own assignments.
4. **The state file must follow the prompt's §State File Format exactly**, so
   the viewer can draw it and later sessions can resume from it. Write the
   graph block once at Step 0, then only append:

   ```
   GRAPH <CURRENT_NAME>_runtime
   # mode=impl
   W1_ICONS = impl.subgraph(wave="W1", status="pending", model="sonnet", work_dirs=["defaults/mods/files"])
   GATE_1   = impl.gate(wave="W1", status="pending", model="opus")
   W1_ICONS -> GATE_1
   W1_ICONS.status = "running"   # 2026-11-17T09:40:00Z
   W1_ICONS.status = "done"   commit_sha="da6f614"   # 2026-11-17T10:02:13Z
   ```

   One node line per node (`id = component.type(...)` with `wave`, `status`,
   `model`, plus `output`/`slug`/`work_dirs` where the prompt asks), one
   `a -> b` line per dependency, and an appended `id.status = "…"` line with
   an ISO timestamp on every change. Never rewrite earlier lines. Notes go in
   `# comments` or extra `key="value"` fields on the status line.
5. Once the state file exists, offer the live view (or start it if the user
   asked to watch): run `${CLAUDE_PLUGIN_ROOT}/bin/meta7-view` in the
   background from the repo root and give the user the URL it prints.

## When to suggest the launcher instead

The prompt is designed to be the whole system prompt of a fresh session. For a
long pipeline run, suggest the user start one in a terminal:
`meta7 EXECUTE CONTEXT=./.harness/ctx/.<name>.context` (or `meta7 <impl file>`),
which runs `claude --system-prompt-file upstream/meta7.prompt`.
