# Dev container of this project (ADR 0035). It starts from the playbook image: agent tools, gitleaks, zsh.
# Add every tool the project needs here, never on the host. Playbook updates change only the tag below.
FROM ghcr.io/ulrichlehner/agent-playbook/devcontainer:0.0.0

# Project tools, for example:
# USER root
# RUN apt-get update && apt-get install -y --no-install-recommends make && rm -rf /var/lib/apt/lists/*
# USER node
#
# Scripts that run Docker: enable the docker-outside-of-docker feature in devcontainer.json (ADR 0050) and add the CLI:
# COPY --from=docker:cli /usr/local/bin/docker /usr/local/bin/docker
# Keep "containerUser": "root" there: the feature's start script then gives the user node the socket (the image has no sudo).
# Files from the project (dependency manifests): set "build": { "context": ".." } there and COPY them by repo path.

# Keep the host user's ids, so files in the project keep their owner (./agent passes them).
ARG UID=1000
ARG GID=1000
USER root
RUN agent-user "$UID" "$GID"
USER node
