# Decisions

Why the playbook is the way it is. One file per decision, in [MADR 4.0](https://github.com/adr/madr) format.

Start with these four: [0027](0027-simple-for-the-user.md) simple for the user, [0022](0022-scope-instructions-not-tooling.md) scope, [0028](0028-managed-playbook-files.md) managed files, [0061](0061-focus-the-playbook.md) focus.

| # | Decision | Status |
| --- | --- | --- |
| [0001](0001-use-madr-for-decisions.md) | Record decisions as MADR 4.0 | accepted |
| [0002](0002-agents-md-single-source.md) | AGENTS.md is the single instruction file | accepted |
| [0003](0003-minimal-always-loaded-context.md) | Keep always-loaded context minimal | accepted, extended by [0057](0057-measured-context-budget.md) |
| [0004](0004-agent-skills-as-unit.md) | Package workflows as Agent Skills | accepted |
| [0005](0005-use-upstream-openspec.md) | Use upstream OpenSpec for changes | accepted |
| [0006](0006-single-orchestrator.md) | One orchestrator talks to the user | superseded by [0032](0032-delegate-without-roles.md) |
| [0007](0007-route-by-model-tier.md) | Route work by model tier, not model name | superseded by [0032](0032-delegate-without-roles.md) |
| [0008](0008-simplified-technical-english.md) | Write in simplified technical English with a closing block | accepted, closing block format superseded by [0046](0046-replies-render-everywhere.md) |
| [0009](0009-visual-output.md) | Prefer diagrams and HTML when they carry the point | accepted |
| [0010](0010-prove-done-enforce-with-checks.md) | Prove done with checks; enforce rules with tools | accepted |
| [0011](0011-self-maintenance-via-prs.md) | Self-maintain through scheduled PRs | accepted |
| [0012](0012-installer-never-overwrites.md) | Installer never overwrites user changes | superseded by [0028](0028-managed-playbook-files.md) |
| [0013](0013-public-repo-privacy-scan.md) | Scan for private data before every merge | accepted |
| [0014](0014-protect-human-attention.md) | Protect human attention: one live status, minimal interrupts | accepted |
| [0015](0015-mit-license.md) | License under MIT | accepted |
| [0016](0016-sandbox-all-agent-tools.md) | Run all agent tools in one sandbox image | accepted, dev container part superseded by [0035](0035-dev-container-and-editors.md), mounts amended by [0050](0050-sandbox-follows-devcontainer-json.md) |
| [0017](0017-conventional-commits-and-semver.md) | Use Conventional Commits and SemVer, with automated releases | accepted |
| [0018](0018-github-repo-standard.md) | One GitHub repository standard: squash merge, rulesets, short PRs | accepted |
| [0019](0019-clean-local-branches.md) | Keep local branches clean with one command | accepted |
| [0020](0020-self-update-via-github-coding-agents.md) | Self-update through GitHub coding agents when no Claude secret is set | accepted |
| [0021](0021-answer-every-review-comment.md) | Answer and resolve every review comment | superseded by [0060](0060-every-review-thread-gets-a-reply.md) |
| [0022](0022-scope-instructions-not-tooling.md) | Scope: instructions for agents, not new tooling | accepted |
| [0023](0023-pr-merge-order.md) | Enforce PR merge order with stacks and a dependency check | accepted, tool replaced by [0056](0056-own-pr-dependency-check.md) |
| [0024](0024-adopt-through-an-agent-guide.md) | Adopt the playbook through an agent guide | accepted |
| [0025](0025-automatic-updates-in-projects.md) | Update projects automatically when they are in use | accepted, trigger superseded by [0064](0064-actions-minutes-in-private-repos.md) |
| [0026](0026-tidy-at-session-start.md) | Tidy local branches automatically at session start | accepted |
| [0027](0027-simple-for-the-user.md) | Simple for the user first | accepted |
| [0028](0028-managed-playbook-files.md) | Playbook files are managed; lessons go upstream | accepted, reporting amended by [0058](0058-agents-report-playbook-problems.md) |
| [0029](0029-docs-for-limited-memory.md) | Write docs for a reader with limited memory | accepted |
| [0030](0030-migrations-for-changed-standards.md) | Migrations bring projects to changed standards | superseded by [0061](0061-focus-the-playbook.md) |
| [0031](0031-the-playbook-follows-itself.md) | The playbook repo follows its own playbook | accepted |
| [0032](0032-delegate-without-roles.md) | Delegate in one rule; no roles, tiers or budgets | superseded by [0052](0052-right-size-models.md) |
| [0033](0033-intent-not-dictation.md) | Treat user input as intent, not dictation | accepted |
| [0034](0034-secret-scan.md) | Scan every PR for secrets with gitleaks | accepted |
| [0035](0035-dev-container-and-editors.md) | One dev container for agents and editors | accepted, made optional by [0047](0047-core-and-optional-guides.md), build amended by [0050](0050-sandbox-follows-devcontainer-json.md) |
| [0036](0036-dependabot-and-security-reports.md) | Dependabot and GitHub security features for updates and reports | accepted |
| [0037](0037-devcontainer-image-name.md) | Name the published image agent-playbook/devcontainer | accepted |
| [0038](0038-conversational-spec-flow.md) | Drive the OpenSpec flow from the conversation | accepted |
| [0039](0039-low-noise-security-findings.md) | Keep the Security tab to findings we can act on | accepted |
| [0040](0040-clear-next-action.md) | Every answer names the next action; open user actions are reminded | accepted |
| [0041](0041-testing-standard.md) | Testing standard: three levels, written with the change, run in the dev container | accepted, made optional by [0047](0047-core-and-optional-guides.md) |
| [0042](0042-breaking-migrations.md) | Breaking migrations: never silent, previewed, and a major release | superseded by [0061](0061-focus-the-playbook.md) |
| [0043](0043-ui-design-standard.md) | UI design standard: tokens first, measured accessibility, no silent visual change | accepted, made optional by [0047](0047-core-and-optional-guides.md) |
| [0044](0044-maintenance-standard.md) | Maintenance standard: agents do the upgrade work, the user merges | accepted, made optional by [0047](0047-core-and-optional-guides.md) |
| [0045](0045-ci-speed-standard.md) | CI speed standard: fast by default, watched over time | accepted, made optional by [0047](0047-core-and-optional-guides.md) |
| [0046](0046-replies-render-everywhere.md) | Replies that render well in every harness, with one closing block | accepted |
| [0047](0047-core-and-optional-guides.md) | A small core, and optional guides that never block | accepted |
| [0048](0048-interactive-commands.md) | Commands the user runs are interactive; agents run the rest | accepted |
| [0049](0049-check-pr-text-in-projects.md) | Check the PR title and description in every project | accepted |
| [0050](0050-sandbox-follows-devcontainer-json.md) | The sandbox follows devcontainer.json for build context and host Docker | accepted |
| [0051](0051-spec-before-code.md) | Spec before code, also when the harness says to act | accepted |
| [0052](0052-right-size-models.md) | The main model plans and reviews; cheaper sub-agents do the work | superseded by [0061](0061-focus-the-playbook.md) |
| [0053](0053-scannable-pr-text.md) | PR descriptions lead with a bold summary and bold-led lines | accepted, opening amended by [0055](0055-pr-context-first.md) |
| [0054](0054-text-sounds-human.md) | Text for people sounds human, and dashes are checked | accepted |
| [0055](0055-pr-context-first.md) | PR descriptions open with a context paragraph | accepted |
| [0056](0056-own-pr-dependency-check.md) | Own script for the PR dependency check | accepted |
| [0057](0057-measured-context-budget.md) | The playbook measures and budgets the context it loads | accepted |
| [0058](0058-agents-report-playbook-problems.md) | Agents report playbook problems upstream on their own | accepted |
| [0059](0059-user-never-needs-the-docs.md) | The user never needs the docs | accepted |
| [0060](0060-every-review-thread-gets-a-reply.md) | Every review thread gets a reply, checked in CI | accepted |
| [0061](0061-focus-the-playbook.md) | Focus the playbook: prove rules, cut upkeep, guides for setups | accepted |
| [0062](0062-keep-the-installer.md) | Keep the installer as the one way to distribute the playbook | accepted |
| [0063](0063-process-fits-the-size-of-the-change.md) | The process fits the size of the change: small changes are built at once, one PR per change | accepted |
| [0064](0064-actions-minutes-in-private-repos.md) | Spend few Actions minutes in private repos | accepted |
| [0065](0065-clean-host-is-a-core-rule.md) | A clean host is a core rule: every tool in the dev container | accepted |
