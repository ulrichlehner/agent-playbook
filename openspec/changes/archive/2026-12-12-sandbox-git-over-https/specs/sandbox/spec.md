## ADDED Requirements

### Requirement: GitHub over HTTPS with the gh login
The sandbox image SHALL send `git@github.com:` and `ssh://git@github.com/` remotes over HTTPS and SHALL use `gh auth git-credential` as the first credential helper for `https://github.com`, so git reaches GitHub without a host SSH agent.

#### Scenario: Zed dev container
- **WHEN** gh is logged in (login volume or `GH_TOKEN`) and the editor forwards no SSH agent
- **THEN** `git pull` on a `git@github.com` remote succeeds
