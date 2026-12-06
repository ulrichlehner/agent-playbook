## Context

Issue #145 comes from a repo that deploys services, not one that builds an app. The `maintain` guide assumes the repo pins exact versions and Dependabot is the only path for updates.

## Decisions

### The `## Stack` line is the switch

A line such as `- postgres 17: compose.yaml; updates: nightly update job (ops/update.sh)` says who applies minor and patch updates. Only then may the Dependabot block use `ignore` with `update-types: [version-update:semver-minor, version-update:semver-patch]`. Without that note the two-group default stays. One switch, visible where agents already look, and no new file.

### One PR per major in that case

With minor and patch gone, a major group would bundle unrelated images into one PR, against "one upgrade per PR". So no `groups` entry for majors there.

### Whole ignore needs a reason and a watch

The ignore entry carries a comment with the reason and a link to the vendor's release policy. The dependency keeps its `## Stack` line, so `due.sh` reports end of life from endoflife.date. Options considered: a version-range ignore (breaks every quarter when the rolling major grows), or a custom check (against "use the stack's own tools").

### Scope of "own update bot"

Clarify in one sentence. Nothing else changes.

## Risks

- An agent may add the `updates:` note to skip work. The skill asks for the job's path, so a reviewer can see it exists.
