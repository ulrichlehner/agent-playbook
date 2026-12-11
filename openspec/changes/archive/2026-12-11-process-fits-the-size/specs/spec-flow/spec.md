## ADDED Requirements

### Requirement: The process fits the size of the change
The agent SHALL build a small change at once, without a proposal and without the gate, and SHALL say in one line that it does so. A change is small only when the user named exactly what they want, it has about 100 changed lines or less, it adds no dependency, it changes no stored data, public interface, security or money, and a revert undoes it. The agent SHALL propose in every other case and when it is unsure.

#### Scenario: Small change
- **WHEN** the user asks for a `--version` flag on a CLI
- **THEN** the agent builds it with a test, and the PR carries `Spec: none - small change: <what>`

#### Scenario: Small change that grows
- **WHEN** the build passes a limit, for example it needs a new dependency
- **THEN** the agent stops and writes a proposal

#### Scenario: Unsure
- **WHEN** the agent cannot tell whether a limit holds
- **THEN** it writes a proposal

### Requirement: One pull request per change
The agent SHALL put the proposal, the code and the archived change into one pull request, so that the user merges once. It SHALL open a plan PR first only when the user wants to review the plan in writing or the build takes more than a few days.

#### Scenario: Built change
- **WHEN** the checks of a built change pass
- **THEN** the agent archives the change in the same PR before it reports
