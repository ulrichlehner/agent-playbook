# Dev container of this project (ADR 0035). It starts from the playbook image: agent tools, gitleaks, zsh.
# Add every tool the project needs here, never on the host. Playbook updates change only the tag below.
FROM ghcr.io/ulrichlehner/agent-playbook-sandbox:0.15.0

# Project tools: shellcheck for scripts/check.sh.
USER root
RUN apt-get update && apt-get install -y --no-install-recommends shellcheck && rm -rf /var/lib/apt/lists/*
USER node

# Keep the host user's ids, so files in the project keep their owner (./agent passes them).
ARG UID=1000
ARG GID=1000
USER root
RUN agent-user "$UID" "$GID"
USER node
