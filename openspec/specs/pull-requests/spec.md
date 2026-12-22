# pull-requests Specification

## Purpose

PR titles and descriptions that a reviewer understands in one minute, checked on GitHub (ADR 0049).

## Requirements

### Requirement: PR text is checked
Every PR that a person or agent opens SHALL pass the `pr-text` check: a Conventional Commit title of at most 72 characters, an opening context paragraph, the summary lines `Result:` and `Next:`, and the sections What changes and Checks filled in. Template hints in HTML comments SHALL NOT count as content.

#### Scenario: Empty template
- **WHEN** a PR is opened in the GitHub UI with the unfilled template
- **THEN** the `pr-text` check fails and names the missing context paragraph and each empty section

#### Scenario: Text fixed
- **WHEN** the author fills in the description
- **THEN** the check runs again on the edit, without a new push

#### Scenario: Bot PR
- **WHEN** Dependabot or the release workflow opens a PR
- **THEN** the check is skipped

### Requirement: Required on GitHub
`github-setup` SHALL make `pr-text` a required check when the workflow exists.

#### Scenario: Setup
- **WHEN** the user runs `./agent github-setup` in a project with `.github/workflows/pr-text.yml`
- **THEN** the plan lists `pr-text` among the required checks

### Requirement: Steps and risk for the reviewer
The PR template SHALL offer a "How to check" section for changes people see, and the `pr` skill SHALL ask for a `Risk: ...; undo: ...` line on risky changes.

#### Scenario: Visible change
- **WHEN** an agent opens a PR that changes what users see
- **THEN** "How to check" lists numbered steps with where, what to do and what should happen

### Requirement: Short and plain like a reply
A PR description SHALL be easy to take in at once, like a reply (ADR 0046). The `pr-text` check SHALL fail when the context paragraph has more than 3 lines or 60 words, What changes has more than 7 bullets, a bullet or a Checks line has more than 25 words, What changes has prose instead of bullets, or the description has more than 30 lines outside `<details>`.

#### Scenario: Long bullet
- **WHEN** a bullet under What changes has 40 words
- **THEN** the check fails and quotes the start of that bullet

### Requirement: Scannable layout
After the context paragraph, a PR description SHALL have bold summary lines `- **Result:**` and `- **Next:**` (and `- **Needs you:**` when the user must act) before any heading. Each bullet under What changes SHALL start with its area in bold, each line under Checks with its result in bold (Pass, Fail, Skipped, Not run), and Spec, Risk, Migration and Depends on lines SHALL sit in a Notes section (ADR 0055).

#### Scenario: Result at the end
- **WHEN** a PR puts `Result:` as plain text after the Checks section
- **THEN** the `pr-text` check fails and says the summary goes first, after the context paragraph

#### Scenario: Raw check output
- **WHEN** a line under Checks reads `` `sh scripts/check.sh` -> pass ``
- **THEN** the check fails and shows the form `- **Pass:** ...`

### Requirement: Dependencies the check cannot see are skipped
The PR dependency check SHALL fail while a listed dependency is open, and SHALL skip, with a notice, a dependency in another repository that its token cannot read.

#### Scenario: Private repo of another organization
- **WHEN** a PR says "Depends on other-org/private-repo#5" and the token gets 403 or 404 for it
- **THEN** the check passes and its log names the dependency and asks the reviewer to check it

#### Scenario: Unknown PR in the same repo
- **WHEN** a PR says "Depends on #999" and that number does not exist in the repo
- **THEN** the check fails and names the missing number

#### Scenario: Open dependency
- **WHEN** a listed dependency is still open
- **THEN** the check fails, as before

### Requirement: Context paragraph first
A PR description SHALL open with a prose paragraph of 1-3 sentences (12-60 words, max 3 lines) that tells a reader with no context what the PR is for and why: the problem or goal and the area it touches. It SHALL come before the summary lines and replaces the `## Why` section (ADR 0055). HTML comments and a fully italic byline line before it do not count.

#### Scenario: Description starts with the summary
- **WHEN** a PR description starts with `- **Result:**`
- **THEN** the `pr-text` check fails and asks for a context paragraph first

#### Scenario: Harness byline
- **WHEN** a description starts with an attribution comment and an italic "_Requested by ..._" line, then the context paragraph
- **THEN** the check passes

#### Scenario: One-word opener
- **WHEN** the opening paragraph is "Fixes login."
- **THEN** the check fails because the paragraph has fewer than 12 words

### Requirement: Reminder after a push
In Claude Code, a `PostToolUse` hook SHALL remind the agent after each successful `git push` to bring the branch's open PR title and description up to date with the `pr` skill. It SHALL stay silent for other commands and for rejected pushes, and SHALL NOT ask the agent to open a PR.

#### Scenario: Push to a branch with a PR
- **WHEN** the agent runs `git push` and the push succeeds
- **THEN** the hook adds a reminder to update the open PR to the agent's context

#### Scenario: Output mentions push
- **WHEN** the agent runs another command whose output contains "git push"
- **THEN** the hook prints nothing

#### Scenario: Rejected push
- **WHEN** the push is rejected or there was nothing to push
- **THEN** the hook prints nothing

### Requirement: Feature PRs name their spec
The `pr-text` check SHALL fail a PR whose title is `feat` or breaking unless the body has a line `Spec: openspec/changes/<name>` or `Spec: none - <reason>`.

#### Scenario: Feature without spec
- **WHEN** a PR titled `feat: add x` has no `Spec:` line
- **THEN** `pr-text` fails and names the missing line

#### Scenario: Fix
- **WHEN** a PR titled `fix: repair x` has no `Spec:` line
- **THEN** `pr-text` passes

### Requirement: Agents do not stop on a red PR
When an agent is about to end its turn on a branch with an open PR, a stop hook SHALL keep it working while a check failed or is still running, once per head commit and check state, so it fixes the failure or says why it cannot.

#### Scenario: Check fails after a push
- **WHEN** the agent ends its turn and the PR's `playbook-files` check failed
- **THEN** the hook continues the turn with the failed check's name and the command to read its log

#### Scenario: Same state again
- **WHEN** the agent ends its turn again and the head commit and check state did not change
- **THEN** the hook stays silent and the turn ends

#### Scenario: Checks green
- **WHEN** all checks passed, or the branch has no open PR
- **THEN** the hook prints nothing

### Requirement: Session start reports red PRs
Session start SHALL list open PRs whose newest run of a check failed, from any author, and tell the agent to fix them before other work.

#### Scenario: PR left red by an earlier session
- **WHEN** a session starts and an open PR has a failed check
- **THEN** session start names the PR and says to fix it first and tell the user in one line

#### Scenario: Failure replaced by a newer run
- **WHEN** a cancelled run of `pr-text` failed and a newer run passed
- **THEN** the PR is not listed

### Requirement: Ready check without hooks or GraphQL
`before-stop.sh --check [<number>...]` SHALL exit non-zero while any given PR (by default the current branch's PR) has a failed or running check or a merge conflict (`mergeable_state` dirty), and the `pr` and `verify` skills SHALL name it as the step before calling a PR ready. The hook, the check and the session-start list SHALL use only the REST API.

#### Scenario: Cloud session above the repo
- **WHEN** the session starts in a folder above the repo, so the repo's hooks never run, and `gh pr` is refused
- **THEN** `before-stop.sh --check` still names the failed check and exits 1

#### Scenario: Merge conflict
- **WHEN** another PR merges first and the agent's PR now conflicts with the base branch
- **THEN** the stop hook, `--check` and the session-start list report the conflict, and the agent merges the base and resolves it before it calls the PR ready

### Requirement: PRs left in conflict by a merge are flagged
After each push to the default branch, the `pr-conflicts` workflow SHALL label every open PR that now conflicts `conflict` and comment once with what to do, and SHALL remove the label when the PR is clean again. The `pr` skill SHALL make the owning agent resolve it unasked.

#### Scenario: Another PR merges first
- **WHEN** PR A merges and open PR B now conflicts with the default branch
- **THEN** B gets the `conflict` label and one comment, its agent is woken and merges the base, and the label goes after its push

### Requirement: Dependency checks run again after the merge
After each push to the default branch, the `pr-conflicts` workflow SHALL re-run a PR's failed `dependencies` check once every PR it depends on is closed, so nobody needs "Update branch". Branches SHALL NOT be required to be up to date, since a push by the workflow token starts no CI.

#### Scenario: Dependency merged
- **WHEN** PR B says "Depends on #A", its check failed, and A merges
- **THEN** B's `dependencies` check runs again and passes without a push to B

### Requirement: No conditional ready
A reply SHALL NOT call a PR ready on a condition such as "once CI finishes". The agent SHALL run `before-stop.sh --check` for every PR the reply calls ready; while a check runs, the reply says the PR is not ready yet and names the check.

#### Scenario: Reply names two PRs
- **WHEN** the agent reports on PR 122 and PR 123 and a check of PR 122 still runs
- **THEN** `before-stop.sh --check 122 123` exits 1 and names the running check
- **AND** the reply says PR 122 is not ready yet and names that check, instead of "ready once CI finishes"

### Requirement: The release PR shows when it is safe to merge
Where the project adopted the guide `github-setup`, the `release-ready` workflow SHALL run after every push to the default branch and with the checks of the release PR, and SHALL keep the open release PR a draft, with a `release-ready` status that names what it waits for, until no workflow runs on the newest default-branch commit, every check on the release PR head has finished green, and no open PR with auto-merge enabled remains. Then it SHALL mark the PR ready for review with the status "Safe to merge".

#### Scenario: Work still landing
- **WHEN** a feature PR merges and release-please is still refreshing the release PR
- **THEN** the release PR is a draft and its `release-ready` status says what is still running

#### Scenario: Checks held or running
- **WHEN** the release PR head has check runs that are queued, running or held for approval
- **THEN** the release PR stays a draft and the status names them

#### Scenario: Checks approved late
- **WHEN** someone approves the held checks after the wait that the last push started has ended
- **THEN** `release-ready` runs again with them and updates the draft and the status

#### Scenario: All in and green
- **WHEN** nothing runs on the default branch, every check on the release PR passed and no auto-merge PR is open
- **THEN** the release PR is ready for review and its status says "Safe to merge"

#### Scenario: A check failed
- **WHEN** a check on the release PR head failed
- **THEN** the release PR stays a draft and the status fails with the name of the check

#### Scenario: No release PR
- **WHEN** no open release PR exists
- **THEN** the workflow changes nothing
