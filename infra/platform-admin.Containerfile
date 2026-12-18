# Build from the repo root:
#   podman build -f infra/platform-admin.Containerfile -t esim-platform-admin .

FROM docker.io/library/node:22.23.5-slim AS build
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 NEXT_TELEMETRY_DISABLED=1
RUN corepack enable
WORKDIR /repo
COPY . .
RUN pnpm install --frozen-lockfile --filter "@esim-platform/platform-admin..."
RUN pnpm --filter @esim-platform/platform-admin build

FROM docker.io/library/node:22.23.5-slim
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 HOSTNAME=0.0.0.0 PORT=3100
WORKDIR /app
COPY --from=build /repo/apps/platform-admin/.next/standalone ./
COPY --from=build /repo/apps/platform-admin/.next/static ./apps/platform-admin/.next/static
USER node
EXPOSE 3100
CMD ["node", "apps/platform-admin/server.js"]
