# Linkding MCP server - https://github.com/si-essence/linkding-mcp
# VERSION comes from get-version.sh (git-<full upstream commit>).
FROM docker.io/library/node:22-alpine AS build

ARG VERSION

RUN apk add --no-cache git
WORKDIR /app
SHELL ["/bin/ash", "-o", "pipefail", "-c"]
RUN set -eu; \
    revision="${VERSION#git-}"; \
    test "${VERSION}" = "git-${revision}"; \
    echo "${revision}" | grep -Eq '^[0-9a-f]{40}$'; \
    git init; \
    git remote add origin https://github.com/si-essence/linkding-mcp.git; \
    git fetch --depth 1 origin "${revision}"; \
    git checkout --detach FETCH_HEAD; \
    test "$(git rev-parse HEAD)" = "${revision}"; \
    npm ci; \
    npm run ci; \
    npm prune --omit=dev

FROM docker.io/library/node:22-alpine

LABEL org.opencontainers.image.title="linkding-mcp"
LABEL org.opencontainers.image.description="Read-only by default MCP server for Linkding bookmarks"
LABEL org.opencontainers.image.vendor="tuxpeople"
LABEL org.opencontainers.image.source="https://github.com/tuxpeople/oci-containers"
LABEL org.opencontainers.image.licenses="MIT"

WORKDIR /app
ENV NODE_ENV=production \
    MCP_TRANSPORT=http \
    PORT=3000 \
    LINKDING_ALLOW_WRITES=false

COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/package.json /app/LICENSE ./

USER 1000:1000
EXPOSE 3000
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s \
    CMD ["node", "-e", "fetch('http://127.0.0.1:'+process.env.PORT+'/health').then(r=>{if(!r.ok)process.exit(1)}).catch(()=>process.exit(1))"]
CMD ["node", "dist/index.js"]
