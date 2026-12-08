# Guides

The playbook has a small core and six guides.

- **Core** applies to every project. It covers how the agent talks to you, plans with specs, records decisions, proves results, and handles git and PRs.
- **Guides** are the author's opinionated setups: proven ways to do one kind of work, such as tests, a user interface, CI or the GitHub repo settings. A guide may bring workflows, scripts and settings. It applies only after you choose it.

Why the split: [ADR 0047](adr/0047-core-and-optional-guides.md).

## Choose guides

Your agent asks once in chat: the full set, your own pick, or the core only. In a terminal, run `./agent guides`.

- **Ticked:** the agent sets the guide up in one PR. From then on it follows the guide, and CI checks it.
- **Not ticked:** nothing changes. The agent does not ask again; `./agent guides` still lists the guide.
- **Already met:** a guide your project already follows is kept without a question.

Your choices are stored in `.agents/playbook.lock`. Change them any time with `./agent guides`.

## Testing

Tests come with every change, not after it. A bug fix starts with a test that fails because of the bug.

- **You get:** one command each for unit, integration and end-to-end tests, run in the dev container and in CI as a required check.
- **Setup changes:** a `## Tests` section in `AGENTS.md`, a CI test job if there is none. It writes no new tests.
- **Read:** [the testing guide](../kit/.agents/skills/testing/guide.md) · [ADR 0041](adr/0041-testing-standard.md)

## UI design

For projects with a user interface: web, app, docs site, email or print. The UI stays consistent because shared tokens and checks carry it.

- **You get:** a design brief, design tokens before components, accessibility measured against [WCAG 2.2](https://www.w3.org/TR/WCAG22/) level AA, and checks in a real browser.
- **Your UI is safe:** the agent never changes what users see without your OK. Each visible step gets its own PR with before and after screenshots.
- **Setup changes:** it writes `docs/design-system.md` with a read-only audit. No visible change.
- **Read:** [the UI design guide](../kit/.agents/skills/ui-design/guide.md) · [UX rules](../kit/.agents/skills/ui-design/ux.md) · [UI pitfalls](../kit/.agents/skills/ui-design/pitfalls.md) · [checklist](../kit/.agents/skills/ui-design/checklist.md) · [ADR 0043](adr/0043-ui-design-standard.md)

## Maintenance

Update bots such as Dependabot raise version numbers. The agent does the work they cannot: security fixes, major versions, end-of-life runtimes, failed update PRs.

- **You get:** a short list of due work at session start, and one PR per upgrade, made with the official upgrade guides and codemods and gated by tests. You only merge.
- **Setup changes:** a `## Stack` section in `AGENTS.md` and Dependabot groups. It upgrades nothing yet.
- **Read:** [the maintenance guide](../kit/.agents/skills/maintain/guide.md) · [ADR 0044](adr/0044-maintenance-standard.md)

## CI speed

CI gets slower in small steps that nobody notices. The agent watches CI times and fixes a slowdown, but never by weakening a check.

- **You get:** PR checks within 10 minutes, runs for outdated pushes cancelled, a time limit on every job, and caches that are really used.
- **Setup changes:** fixes to your workflows, with CI times before and after.
- **Read:** [the CI speed guide](../kit/.agents/skills/ci-speed/guide.md) · [ADR 0045](adr/0045-ci-speed-standard.md)

## Dev tooling

Nothing is installed on your computer. Every dev tool runs in the dev container: a Docker container with the project's tools, which your editor and CI use too.

- **You get:** the same build, test and run tasks and debug configs in VS Code and Zed, checked to match.
- **Setup changes:** missing tools move into `.devcontainer/Dockerfile`, and editor configs are added. It never overwrites your own files.
- **Read:** [the dev tooling guide](../kit/.agents/skills/dev-tooling/guide.md) (with common pitfalls) · [ADR 0035](adr/0035-dev-container-and-editors.md)

## GitHub setup

One standard for every repository, so commits, releases and agents work together.

- **You get:** squash-only merges, a default-branch ruleset with required checks, Dependabot PRs merged on green CI, checks for PR order, conflicts and unanswered review threads, and GitHub's security features.
- **Setup changes:** four workflows in `.github/workflows/`, and repository settings after you confirm the plan.
- **Read:** [the GitHub setup guide](../kit/.agents/skills/github-setup/guide.md) · [commands](helpers.md#github-setup)
