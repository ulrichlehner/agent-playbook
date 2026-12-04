# agent-playbook sandbox: every agent tool lives here, nothing on the host (ADR 0016).
# Used by ./agent (Apple container or Docker) and by .devcontainer/ (Codespaces, VS Code).
# Versions are pinned. The weekly self-update bumps them by PR.
# Docker official image via the AWS public mirror (no Docker Hub rate limits).
FROM public.ecr.aws/docker/library/node:22-bookworm-slim

ARG CLAUDE_CODE_VERSION=2.1.336
ARG CODEX_VERSION=0.174.0
ARG OPENCODE_VERSION=1.19.6
ARG OPENSPEC_VERSION=2.3.0
ARG GITLEAKS_VERSION=8.28.0
ARG STARSHIP_VERSION=1.26.0
ARG UID=1000
ARG GID=1000

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git gh jq less openssh-client ripgrep procps tini unzip \
      zsh zsh-autosuggestions zsh-syntax-highlighting fzf \
 && rm -rf /var/lib/apt/lists/*

RUN npm install -g --no-fund --no-audit \
      "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
      "@openai/codex@${CODEX_VERSION}" \
      "opencode-ai@${OPENCODE_VERSION}" \
      "@fission-ai/openspec@${OPENSPEC_VERSION}" \
 && npm cache clean --force

# Secret scanner (ADR 0034), from its pinned release.
RUN set -eu; arch="$(dpkg --print-architecture)"; case "$arch" in amd64) arch=x64 ;; esac; \
    curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/v${GITLEAKS_VERSION}/gitleaks_${GITLEAKS_VERSION}_linux_${arch}.tar.gz" \
      | tar -xz -C /usr/local/bin gitleaks

# Prompt (ADR 0035): the native release binary, checked against its published checksum.
RUN set -eu; arch="$(uname -m)"; \
    f="starship-${arch}-unknown-linux-musl.tar.gz"; \
    base="https://github.com/starship/starship/releases/download/v${STARSHIP_VERSION}"; \
    cd /tmp && curl -fsSLO "$base/$f" && curl -fsSL "$base/$f.sha256" | sed "s|\$|  $f|" | sha256sum -c - \
    && tar -xzf "$f" -C /usr/local/bin starship && rm -f "$f"

# Shell (ADR 0035): zsh with completion, suggestions, highlighting, fzf and Starship. History stays in the project.
COPY zshrc /etc/zsh/zshrc.agent
COPY starship.toml /etc/starship.toml
COPY agent-user /usr/local/bin/agent-user
RUN echo '. /etc/zsh/zshrc.agent' >> /etc/zsh/zshrc && chsh -s /bin/zsh node

# Non-root user "node" with the host user's ids (agent-user remaps them).
RUN agent-user "$UID" "$GID" && git config --system --add safe.directory '*'

ENV OPENSPEC_TELEMETRY=0 \
    DISABLE_AUTOUPDATER=1 \
    SHELL=/bin/zsh \
    AGENT_SANDBOX=1

USER node
WORKDIR /work
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["zsh"]
