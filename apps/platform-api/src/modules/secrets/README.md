# Secrets

The only place that reads or writes secret values.

Will contain:

- the `SecretStore` interface: put, get, rotate and delete
- the first version of the store, using Podman secrets

The database holds only the name of a secret (`*_secret_ref`), never its value. Secret
values are never logged.

Nothing is built here yet.
