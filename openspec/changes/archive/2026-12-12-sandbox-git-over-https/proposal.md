## Why

In a dev container opened from Zed, `git pull` failed with "Permission denied (publickey)" on `git@github.com` remotes. VS Code forwards the host's SSH agent and credential helper into the container; Zed forwards neither, and `./agent` mounts no host credentials at all (ADR 0016). Four projects hit it on the same day. The user asked for the fix in the playbook, since it ships the dev container.

## What Changes

- **Git over HTTPS:** the sandbox image rewrites `git@github.com:` and `ssh://git@github.com/` to HTTPS in its system git config.
- **gh answers for GitHub:** `gh auth git-credential` is the first credential helper for `https://github.com`. It uses the gh login in the login volume or `GH_TOKEN`. A helper an editor forwards still answers after it.
- **Guide:** the dev-tooling pitfall names the real cause and the fix (`gh auth login` once).
- **CI:** the sandbox job checks the rewrite and the helper.

## Impact

- Specs: `sandbox` (new requirement).
- Kit: `.agents/sandbox/Dockerfile`, `dev-tooling` guide.
- Projects: no step. The next image has it. A project without a gh login gets a password prompt for GitHub instead of SSH; `gh auth login` once fixes it.
