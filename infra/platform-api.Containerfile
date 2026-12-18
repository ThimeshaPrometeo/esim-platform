# Build from the repo root:
#   podman build -f infra/platform-api.Containerfile -t esim-platform-api .

FROM docker.io/library/node:22.23.5-slim AS build
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0
RUN corepack enable
WORKDIR /repo
COPY . .
RUN pnpm install --frozen-lockfile --filter "@esim-platform/platform-api..."
RUN pnpm --filter @esim-platform/platform-api build
# the packages needed at run time only, without the build tools
RUN pnpm --filter @esim-platform/platform-api deploy --prod --legacy /out

FROM docker.io/library/node:22.23.5-slim
ENV NODE_ENV=production
WORKDIR /app
COPY --from=build /out/package.json ./
COPY --from=build /out/node_modules ./node_modules
COPY --from=build /repo/apps/platform-api/dist ./dist
USER node
EXPOSE 5000
# the worker uses the same image with: node dist/main.worker.js
CMD ["node", "dist/main.api.js"]
