## Context

Issue #140 lists five findings from adopting 0.35 in a private repo on GitHub Free. Two were fixed without a spec (auto-merge report, Dependabot holds). This change covers the other three.

## Decisions

### Codex gets the same hooks as Claude Code

Codex reads `.codex/hooks.json` in trusted projects. Its `PostToolUse` payload has `tool_input.command` and `tool_response` like Claude Code, and it accepts the same `hookSpecificOutput.additionalContext` reply. `SessionStart` is supported too, so both kit hooks are wired. Codex sets no project-dir variable: `after-push.sh` uses `CLAUDE_PROJECT_DIR`, else the payload's `cwd`, else the current directory. `session-start.sh` already runs from the working directory.

The installer treats `.codex/hooks.json` like `.claude/settings.json`: user-owned, added once, kit hooks merged with jq when missing. Codex skips new project hooks until the user trusts them once with `/hooks`. A script cannot see whether they are trusted, so the installer's summary says it once.

opencode has plugins, not command hooks. It keeps rule 11 and rule 12 as written. Out of scope.

### Own script for PR dependencies

`gregsdennis/dependencies-action` has no option to skip a dependency it cannot read. Options: fork it, wrap it with `continue-on-error` (hides real failures), or a small script with `gh api`. A script is about 40 lines of POSIX sh, removes a third-party action from every adopted project, and can tell "not visible" from "not found":

- Same repo, 404: fail ("#12 not found").
- Other repo, 403 or 404: pass with a `::notice::` that names the dependency and asks the reviewer to check it by hand.
- Open: fail, as today. Merged or closed: pass.

It accepts the forms the action accepts today: `#N`, `owner/repo#N`, `owner/repo/pull/N`, a full URL, a Markdown link. A token with wider access is out of scope; a project can add it later.

### Brand build in a container

`brand/build.sh` keeps its pinned venv, but creates it only where installing is allowed: inside a container (`/.dockerenv` or `/run/.containerenv`) or CI (`CI=true`). On the host it runs `./agent sh brand/build.sh "$@"`. `scripts/check.sh` skips the brand step with a note when it is on the host and `./agent` cannot start a container.

## Risks

- The dependency script must parse PR bodies safely: it reads the body from the event file with jq and never evaluates it.
- A Codex user who never trusts the hooks loses only the reminders; the rules still say the same.
