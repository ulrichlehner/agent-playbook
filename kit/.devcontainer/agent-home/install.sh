#!/bin/sh
# Nothing to install: agent-home-init ships in the playbook image. This local feature only declares it as an
# entrypoint (devcontainer-feature.json). The image label does the same, but Zed runs only feature entrypoints,
# so in Zed the login volume kept another user's owner and the first write to ~ failed with EACCES.
exit 0
