---
name: view
description: Open the live meta7 state-graph viewer for this repo (draws .harness/impl/*.state.graph as a DAG with node status, history and the append-only log, and follows the file as a run writes it). Use when the user wants to see, watch, visualize or open a meta7 state graph / .state.graph, or the meta7 simulation (meta7.html).
argument-hint: "[path to .state.graph or dir] [--sim]"
---

# meta7 view

1. From the repo root, run in the background (it is a small server on
   127.0.0.1 that keeps running):

   `${CLAUDE_PLUGIN_ROOT}/bin/meta7-view $ARGUMENTS`

   (`${CLAUDE_PLUGIN_ROOT}` is two levels above this file's base directory if
   it shows unexpanded.) With no arguments it finds every `*.state.graph`
   under the impl root from `.harness/meta7.yaml` (default `.harness/impl`)
   and `.harness`, newest first, and opens the browser on the newest one.
   It tries port 7347 first, so a reopened tab usually still works.
2. Read the first output line and give the user the URL. The page has a file
   picker for the other state files, and updates within a second of each
   append.
3. `--sim` opens the upstream pipeline simulation (`upstream/meta7.html`)
   instead: click nodes to inject failures, watch retries and back-arcs.
4. If no browser should open (remote/headless), add `--no-open`.

The viewer reads the spec format from meta7.prompt §State File Format
(`GRAPH`, `id = component.type(...)`, `a -> b`, `id.status = "…"`) and,
loosely, older hand-written run logs (`WAVE 1 -> [A ∥ B]` with indented
`ID … status=done` lines).
