## 1. Sandbox image

- [x] 1.1 Dockerfile with pinned tool versions and a non-root user that matches the host uid
- [x] 1.2 Base image from the AWS public mirror

## 2. Launcher

- [x] 2.1 `ap` picks Apple `container`, Docker or Podman, with `AP_RUNTIME` override
- [x] 2.2 Offer Apple `container` install on Apple silicon; else point to Codespaces
- [x] 2.3 Mount only the project and the `ap-home` volume; pass API keys and git identity as env
- [x] 2.4 `doctor`, `rebuild`, `shell` commands

## 3. Integration

- [x] 3.1 Devcontainer file in the kit
- [x] 3.2 Installer runs OpenSpec init in the sandbox
- [x] 3.3 CI job builds the image and runs each tool
- [x] 3.4 ADR 0016, README, maintenance sources
