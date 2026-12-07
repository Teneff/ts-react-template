# syntax=docker/dockerfile:1
ARG NODE_VERSION=24

# ---- build: Node + pnpm (version pinned by "packageManager" in package.json) ----
FROM node:${NODE_VERSION}-alpine AS build
ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0
RUN corepack enable
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN --mount=type=cache,id=pnpm-store,target=/pnpm-store \
    pnpm install --frozen-lockfile --store-dir=/pnpm-store
COPY . .
RUN pnpm run build

# ---- runtime: static files served by nginx as a non-root user ----
FROM nginxinc/nginx-unprivileged:alpine AS runtime
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- "http://127.0.0.1:8080/" > /dev/null || exit 1
