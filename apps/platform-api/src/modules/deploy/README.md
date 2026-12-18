# Deploy

Runs tenant containers.

Will contain:

- starting, upgrading and removing a tenant's web, API and worker containers with Podman
- running the `migrate` command of the tenant image
- the record of each tenant's deployed version

The provisioning module decides when these happen. This module only carries them out.

Nothing is built here yet.
