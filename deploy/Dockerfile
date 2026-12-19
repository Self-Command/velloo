# syntax=docker/dockerfile:1.7

FROM oven/bun:1.4.5 AS build

ARG VELLOO_VERSION=0.11.1-deploy.local
ENV VELLOO_VERSION=${VELLOO_VERSION}

WORKDIR /src
COPY . .

RUN bun install --frozen-lockfile

RUN bun -e 'const fs = require("node:fs"); const version = process.env.VELLOO_VERSION; for (const file of ["package.json", "packages/cli/package.json", "plugins/claude/velloo/.claude-plugin/plugin.json", "plugins/gemini/gemini-extension.json"]) { const data = JSON.parse(fs.readFileSync(file, "utf8")); data.version = version; fs.writeFileSync(file, JSON.stringify(data, null, 2) + "\n"); }'

ENV VELLOO_BUILD_CHANNEL=stable \
    VELLOO_BUILD_CLOUD_URL=https://api.velloo.ai

RUN bun packages/cli/build.ts

RUN cd packages/cli/dist \
    && bun -e 'const fs = require("node:fs"); const pkg = JSON.parse(fs.readFileSync("package.json", "utf8")); delete pkg.optionalDependencies; fs.writeFileSync("package.json", JSON.stringify(pkg, null, 2) + "\n");' \
    && bun install --production --ignore-scripts

FROM oven/bun:1.4.5 AS runtime

ENV NODE_ENV=production \
    DEBIAN_FRONTEND=noninteractive \
    VELLOO_DISABLE_UPDATE_CHECK=1 \
    VELLOO_KEEP_ALIVE=1 \
    VELLOO_PROJECT_DIR=/data \
    VELLOO_PORT=4400 \
    VELLOO_RENDER_PORT=4402

WORKDIR /opt/velloo

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /src/packages/cli/dist/ /opt/velloo/
COPY deploy/entrypoint.sh /usr/local/bin/velloo-entrypoint

RUN printf '#!/bin/sh\nexec bun --no-install --no-env-file /opt/velloo/cli.js "$@"\n' > /usr/local/bin/velloo \
    && chmod +x /usr/local/bin/velloo /usr/local/bin/velloo-entrypoint \
    && mkdir -p /data \
    && velloo browser install --with-deps

VOLUME ["/data"]
EXPOSE 4400 4402

ENTRYPOINT ["/usr/local/bin/velloo-entrypoint"]

