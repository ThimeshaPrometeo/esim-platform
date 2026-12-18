# Provisioning

Creates and changes tenants automatically.

Will contain:

- the runner that carries out a job's steps in order
- the create-tenant, upgrade, suspend, resume, backup and delete workflows
- the individual steps

Every step must be safe to repeat, able to resume from the last finished step, and
cancellable with clean-up. The Yesim API and SFTP checks run before anything is created.

The jobs run in the worker (`main.worker.ts`), not in the API.

Nothing is built here yet.
