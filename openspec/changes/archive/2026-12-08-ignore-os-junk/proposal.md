## Why

On 2026-12-08 the user found untracked `.DS_Store` files in this repo (`.DS_Store`, `docs/.DS_Store`). macOS Finder writes one into every folder it opens. The playbook never makes sure a project ignores them, so each project depends on its own `.gitignore`. This repo had no such line, and a new project that adopts the playbook may not have one either. One `git add -A` then commits them.

## What Changes

- **This repo ignores `.DS_Store`** (done in the same PR as this plan, a small fix).
- **The installer makes sure every project ignores `.DS_Store`:** when the project's own ignore rules do not already cover it, the installer appends `.DS_Store` to `.gitignore` (and creates the file if needed). It reports the change like any other. Nothing happens when the project already ignores it.
- **Committed copies are left alone:** none were found in the adopting projects, so no removal step and no check. If one turns up later, a check is the next step.

## Impact

- Capability `installer`: one modified requirement (the installer may add one line to `.gitignore`), one added requirement.
- Kit: `install.sh` only. No skill or `AGENTS.md` text, so the context footprint does not change.
- Migration: none needed; the next playbook update adds the line by itself.
- Proof: installer smoke test in `scripts/check.sh` (fresh project gets the line, a project that already ignores it is unchanged, a second run changes nothing).
