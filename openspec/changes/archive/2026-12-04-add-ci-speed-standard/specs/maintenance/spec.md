## MODIFIED Requirements

### Requirement: Due maintenance surfaces at session start
Session start SHALL list, at most once a day, open high or critical security alerts, stack items whose end of life has passed or is less than 6 months away, and slow CI (`ci-speed` capability). It SHALL list open Dependabot PRs as upgrade work for the agent.

#### Scenario: Runtime near end of life
- **WHEN** `## Stack` lists `nodejs 18` and its end of life has passed
- **THEN** `due.sh` prints `- end of life: nodejs 18 since <date>` and the agent offers "Fix now" and "Later"

#### Scenario: Nothing due
- **WHEN** there are no alerts and no stack item is near end of life, or the network is down
- **THEN** `due.sh` prints nothing
