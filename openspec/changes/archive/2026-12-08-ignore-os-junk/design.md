## Context

`install.sh` changes no project-owned file except the playbook block in `AGENTS.md`. `.gitignore` is project-owned, so the installer cannot ship it as a managed file.

## Decisions

### Append one line, only when needed

The installer asks git whether `.DS_Store` is ignored, with the user's global excludes switched off (`git -c core.excludesFile=/dev/null check-ignore -q --no-index .DS_Store`), so a line in a personal global ignore file does not hide the gap for other clones. If it is not ignored, the installer appends `.DS_Store` to `.gitignore`. Outside a git repo it falls back to `grep -qx`.

### No check, no removal

A scan of the user's adopting projects found no committed `.DS_Store`. A check would cost CI time for a case that the ignore line already prevents.

### Only `.DS_Store`

The user works on macOS. `Thumbs.db` and editor files stay out until a project shows the need.

## Risks

- A project that wants `.DS_Store` tracked (rare) can negate it with `!.DS_Store`; `check-ignore` then reports it as not ignored and the installer would append it again. The installer appends only when the file has no `.DS_Store` line at all, ignored or negated.
