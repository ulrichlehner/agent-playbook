# git-hygiene Specification

## Purpose

Local git state matches reality, and agents never move files under the user or each other.

## Requirements

### Requirement: Own worktree per agent
`worktree.sh <branch>` SHALL create a git worktree for the branch outside the project folder, at `<parent>/.worktrees/<project>/<branch with / as ->`, start a new branch at `origin/<main>`, copy the project's `.env`, and print the path. It SHALL leave the project's checkout untouched, print the existing path when the branch already has a worktree, and refuse inside a container.

#### Scenario: Agent next to the user's editor
- **WHEN** an agent runs `worktree.sh claude/x` in a project the user has open
- **THEN** it prints `<parent>/.worktrees/<project>/claude-x`, that folder is on `claude/x` with the project's `.env`, and `git status` in the project is unchanged

### Requirement: Tidy is safe in worktrees
In a linked worktree, `tidy.sh` SHALL fetch without prune and SHALL NOT switch branch or delete anything. In the project, it SHALL remove worktrees of merged branches only when they are clean and every commit was pushed, and SHALL keep any other worktree with the reason.

#### Scenario: Merged branch in a worktree
- **WHEN** session start runs `tidy.sh` in a worktree whose branch was merged
- **THEN** it exits 0 and the worktree stays on its branch

#### Scenario: Cleanup from the project
- **WHEN** `tidy.sh` runs in the project and two worktrees' branches were merged, one clean, one with uncommitted changes
- **THEN** the clean worktree and its branch are removed, and the other stays
