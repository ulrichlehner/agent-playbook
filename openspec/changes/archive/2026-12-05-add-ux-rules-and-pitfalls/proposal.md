## Why

The `ui-design` guide sets up tokens and accessibility, but says little about how a UI should behave and nothing about the traps that ship again and again (motion, fonts, scans that miss states, dev containers). These lessons were learned in real web projects. They are generic, so every project should get them.

## What Changes

- `ui-design`: new `ux.md` (UX rules with a check) and `pitfalls.md` (symptom and fix per trap); more checklist items; stricter "Verify" steps.
- `dev-tooling`: a pitfalls section for dev containers.
- `git-hygiene`: keep the repository small.
- `pr`: describe the end state; steps to check a visible change.
- `maintain`: drift without a version number.

## Impact

- Kit skills only. No project files change: `Migration: none` (guidance only, nothing to bring up to date).
