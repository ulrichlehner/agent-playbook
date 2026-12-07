## Context

ADR 0028 says general lessons go upstream through `retro`, which asks the user once. The user wants this automatic: users of adopting projects do not know the mechanism and should not have to think about it. Reports go to a public repo, so privacy has to be enforced by a check, not by care.

## Decisions

### What counts as a playbook problem

The agent reports when the cause is in the playbook, not in the project:

1. A managed script, check or workflow fails because of its own bug.
2. Two playbook rules, or a rule and a check, contradict each other, or a harness default keeps beating a rule.
3. A skill misses a step the task needed, or gives a step that is wrong for a common setup.
4. The user corrects a behaviour that the playbook caused (today's `retro` "General" case).
5. The agent is about to edit a managed file or add a local override to get around the playbook.

Not reported: project-only needs, one-off mistakes, questions about how to use the playbook.

### File first, tell after

The agent files without asking and says so in one line of its reply, with the link. Rule 7 ("ask before you publish") does not apply to a report made through the script: the script is the privacy gate, the text holds no project detail, and the user chose this default. If the script refuses the text, the agent rewrites it; it never publishes around the script.

### Issue, not PR

An agent in a project does not see the playbook's source layout (`kit/` versus the install), its ADRs, migrations, budgets or checks. A PR from there would skip the playbook's own spec gate and need a fork and push rights. An issue needs only read access to a public repo, carries less text that could leak, and becomes input for the maintainer's `spec-flow`. The issue may include a proposed fix in words.

### One script does the mechanics

`upstream-report.sh` keeps the skill short and makes the steps the same in every harness:

- `find <words>`: lists open and recently closed issues with similar titles. The agent picks one or none.
- `new <title> <file>` or `add <number> <file>`: opens an issue or adds a "seen again" comment with the new context.
- Before it sends anything it fails on: a gitleaks finding (`secret-scan.sh`), the project's remote owner or repo name, the git user name or email, the host name, or an absolute path of the project.
- It appends one footer line: playbook version and harness, no project name.
- The target repo is `ulrichlehner/agent-playbook`; `AGENT_PLAYBOOK_REPO` points a fork to its own source, as in `install.sh`.
- No `gh`, no login, or no access (some cloud sessions scope GitHub to the project's repos): it prints a prefilled `issues/new` link. The agent gives the user that link in one line; that is the only case where the user acts.

A "seen again" comment counts how often a problem shows up, which helps triage more than duplicate issues.

### Triage in this repo

This repo runs the kit's session start too. When it runs in the playbook source (it has `kit/`), it lists open issues that carry the report footer, so the maintainer agent sees them at the start of the next session.

### Hard trigger

`playbook-check.sh` already fails on an edited managed file. Its last line changes from a link to the command to run. That turns the most common local workaround into a report. The other triggers rely on the `retro` description and rule 13; the eval task measures whether that is enough.

## Risks

- **Noise:** agents may report project problems as playbook problems. The trigger list says what does not count, `find` dedupes, and triage can close with a reason.
- **Leaks:** the script blocks known identifiers, but not every private word. The skill still says to describe only the general case, and the script prints the final text into the session so the agent reads it once.
- **Other adopters:** the playbook is public. People who adopt it file under their own GitHub account. The migration notice says so and names `AGENT_PLAYBOOK_REPORTS=link` to always print the link instead of filing.
