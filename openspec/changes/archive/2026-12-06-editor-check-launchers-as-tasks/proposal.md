## Why

`editor-check.sh` compared VS Code tasks with Zed tasks, and VS Code launch configs with Zed debug configs. A sound setup fails it: VS Code starts a dev server from a launch config (F5, opens the browser when ready), but Zed's debugger cannot run such a config, so Zed starts the same server as a task, labelled with its URL because Zed cannot open the browser. The guide could not be adopted without giving up the F5 launchers.

## What Changes

- `editor-check.sh` compares the set of all commands per editor: tasks and debug/launch configs together.
- A trailing parenthetical that holds an address (`(localhost:4321)`, `(http://...)`, `(:8080)`) is ignored when names are compared.
- The `dev-tooling` skill says so in rule 3.

## Impact

- Capability: `dev-environment`. Kit: `editor-check.sh`, `dev-tooling` skill.
- Migration: none. The check only accepts more setups; every setup that passed before still passes.
