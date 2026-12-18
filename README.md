# esim-platform

The platform (control plane) for the eSIM system. Only our own staff use it. It manages
tenants, their plans and limits, and creates new tenants automatically.

Tenant code lives in the separate `esim-tenant` repo and is never copied here.

## What is in this repo

| Folder | What it is |
|---|---|
| `apps/platform-api` | The backend (NestJS): an HTTP API and a worker for provisioning jobs |
| `apps/platform-admin` | The staff website (Next.js) |
| `packages/contracts` | Shared types: the calls made to a tenant, and the tenant's environment variable names |
| `packages/config` | Shared TypeScript, ESLint and Prettier settings |
| `infra` | The compose file and Containerfiles (Podman only) |

## Ports

| Service | Address |
|---|---|
| platform-admin | http://localhost:3100 |
| platform-api | http://localhost:5000 |
| API documentation (Swagger) | http://localhost:5000/docs |
| Postgres | localhost:5433 |

## Run it without containers

You need Node 22.23.5 and pnpm 12.26.0.

```bash
pnpm install
pnpm dev
```

This starts the API and the website. To start the worker too:

```bash
pnpm --filter @esim-platform/platform-api dev:worker
```

## Run it with Podman

First time only: install Podman from https://podman.io, then set it up.

```bash
pip3 install --user podman-compose
podman machine init        # macOS and Windows only
podman machine start       # macOS and Windows only
```

`podman compose` hands the work to another program. Make sure it uses `podman-compose`:

```bash
export PODMAN_COMPOSE_PROVIDER=podman-compose
```

If it says `podman-compose` is not found, add the folder pip installed it into to your `PATH`.
On macOS with the built-in Python that is `$HOME/Library/Python/3.9/bin`.

Then, from the root of the repo:

```bash
cp .env.example .env       # then set PLATFORM_DB_PASSWORD in .env
podman compose --env-file .env -f infra/compose.yaml up --build -d
```

Stop `pnpm dev` first, because both use the same ports.

Check that it works:

```bash
curl http://localhost:5000/health        # {"status":"ok"}
curl http://localhost:3100/api/health    # the same answer, through the website
podman compose --env-file .env -f infra/compose.yaml exec postgres pg_isready
```

Stop it:

```bash
podman compose --env-file .env -f infra/compose.yaml down
```

The database is kept between runs. To delete it as well, add `-v` to the `down` command.

## Database

The platform database schema lives in `apps/platform-api/prisma/`:

- `schema.prisma`: the 19 platform tables
- `migrations/`: the SQL that builds the database, applied in order

Prisma reads `DATABASE_URL` from the root `.env` (see `.env.example`; port 5433 is the Postgres from compose). Start Postgres first:

```bash
podman compose --env-file .env -f infra/compose.yaml up -d postgres
```

Then, from `apps/platform-api`:

```bash
pnpm db:migrate         # apply all migrations to the local database
pnpm db:reset           # wipe the local database and rebuild it from all migrations
pnpm test:integration   # build a throwaway database from all migrations and test it
pnpm migrate:check      # fail if the migrations and schema.prisma differ
```

`db:reset` only runs against `127.0.0.1` or `localhost` on port 5433, so it can never wipe a database on a server. The integration tests create and drop their own database and never touch the local data.

To change the schema: edit `schema.prisma`, then run `pnpm exec prisma migrate dev --name <short-name>` to create a new migration. Never edit a migration that has already been merged.

## Checks

```bash
pnpm lint
pnpm typecheck
pnpm test
pnpm format        # fixes the formatting
```

Every pull request into `dev` or `main` also runs integration tests, the migration check, a secret scan, a dependency audit and a forbidden-terms check (see `BRANCHING.md`).

## Rules

- Never commit secrets. `.env` is ignored by git; only `.env.example` is committed.
- The database stores only the names of secrets, never their values.
- API documentation is in Swagger. Document every new endpoint there.
