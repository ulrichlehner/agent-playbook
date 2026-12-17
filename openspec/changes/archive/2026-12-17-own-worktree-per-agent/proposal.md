## Why

On the user's own machine, agents (a remote-control session, a second session) work in the same checkout the user has open in the editor. Every `pull`, `merge`, `rebase` or `reset` they run rewrites files under the user, so the editor's git panel flashes changes that vanish again; a playbook update brought in by such a merge rewrites all of `.agents/` at once. A `reset` can also throw away the user's uncommitted edits. Stale `.git/index.lock` files from an editor and an agent using git at once were seen in two more projects before. And `tidy.sh` exits with an error in a linked worktree whose branch was merged: it tries to switch to `main`, which is checked out in the project itself.

## What Changes

- **New `git-hygiene/worktree.sh <branch>`:** creates a worktree for the branch next to the project, outside it (`<parent>/.worktrees/<project>/<branch>`), from `origin/<main>` for a new branch, copies the project's `.env`, and prints the path. It prints the existing path when the branch already has a worktree, and refuses inside a container, where a folder next to the project would vanish.
- **`git-hygiene` rule 6, one checkout, one writer:** an agent that shares the checkout with the user's editor or another agent works in its own worktree and never moves the shared one.
- **`tidy.sh` in a worktree:** fetches without prune, never switches branch and deletes nothing.
- **`tidy.sh` in the project:** removes worktrees of merged branches that are clean and pushed, then their branches; it keeps a worktree with changes and says why.

## Capabilities

### New Capabilities

- `git-hygiene`: own worktree per agent, worktree-safe tidy.

### Modified Capabilities

None.

## Impact

- Kit: `.agents/skills/git-hygiene/worktree.sh` (new), `tidy.sh`, `SKILL.md`. No step in projects.
- Footprint: +1 rule in the `git-hygiene` skill body; nothing that every session loads.
