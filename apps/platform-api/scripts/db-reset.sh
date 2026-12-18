#!/bin/sh
# Wipes the LOCAL platform database and rebuilds it from all migrations.
# Only works on the podman compose Postgres (127.0.0.1 or localhost, port 5433),
# so it can never wipe a database on a server.
set -eu

cd "$(dirname "$0")/.."

# Use DATABASE_URL from the environment, or from the repo root .env.
if [ -z "${DATABASE_URL:-}" ] && [ -f ../../.env ]; then
  DATABASE_URL=$(grep -E '^DATABASE_URL=' ../../.env | tail -n 1 | cut -d= -f2-)
fi

if [ -z "${DATABASE_URL:-}" ]; then
  echo "DATABASE_URL is not set. Add it to the repo root .env (see .env.example)." >&2
  exit 1
fi

case "$DATABASE_URL" in
  *@127.0.0.1:5433/* | *@localhost:5433/*) ;;
  *)
    echo "Refusing to reset: DATABASE_URL must point at 127.0.0.1:5433 or localhost:5433 (the local podman compose database)." >&2
    exit 1
    ;;
esac

echo "Resetting the local platform database on port 5433..."
DATABASE_URL="$DATABASE_URL" pnpm exec prisma migrate reset --force
