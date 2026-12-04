## 1. Image and shell

- [x] 1.1 Add zsh, Starship, plugins and fzf to the sandbox image
- [x] 1.2 Persist history in `.devcontainer/.history/`
- [x] 1.3 Publish the image on each release

## 2. Dev container and editors

- [x] 2.1 Add `.devcontainer/Dockerfile` FROM the published image; installer sets the tag
- [x] 2.2 `./agent` builds it, with a local fallback for the base image
- [x] 2.3 Add VS Code and Zed tasks and launch configs, and `editor-check.sh`

## 3. Standard

- [x] 3.1 Kit rule 9, migration 0004, ADR 0035
- [x] 3.2 Docs and dogfood
