# syntax=docker/dockerfile:1

# proxmox-mcp-server from PyPI. Upstream publishes no versioned image (Docker's
# mcp/proxmox only has `latest`), so this one is pinned via requirements.txt.

# Build stage: virtualenv with the pinned package
FROM python:3.15-slim-bookworm AS build

COPY requirements.txt /tmp/requirements.txt
RUN python -m venv /opt/venv && \
    /opt/venv/bin/pip install --disable-pip-version-check --no-cache-dir -r /tmp/requirements.txt && \
    # pip and wheel are never used at runtime. setuptools stays: it is a
    # declared runtime dependency of proxmox-mcp-server.
    /opt/venv/bin/pip uninstall --yes pip wheel

# Runtime stage
FROM python:3.15-slim-bookworm

LABEL org.opencontainers.image.title="proxmox-mcp"
LABEL org.opencontainers.image.description="MCP server for Proxmox VE (proxmox-mcp-server from PyPI), stdio"
LABEL org.opencontainers.image.vendor="tuxpeople"
LABEL org.opencontainers.image.source="https://github.com/tuxpeople/oci-containers"

# Security updates: Debian fixes CVEs before the base image tag is refreshed.
# The base image's own pip is removed for the same reason; nothing installs
# packages at runtime.
# hadolint ignore=DL3005
RUN apt-get update && \
    apt-get upgrade -y --no-install-recommends && \
    rm -rf /var/lib/apt/lists/* && \
    pip uninstall --yes pip && \
    groupadd --gid 1000 mcp && \
    useradd --uid 1000 --gid mcp --no-create-home --shell /usr/sbin/nologin mcp

COPY --from=build /opt/venv /opt/venv

# PYTHONUNBUFFERED: stderr logs appear immediately; stdout is the MCP channel
# PYTHONDONTWRITEBYTECODE: runs on a read-only root filesystem
ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1

USER 1000
WORKDIR /tmp

# stdio MCP server: start it with `proxmox-mcp-server` as command (see
# README.md). The default keeps the container alive for the Goss tests.
CMD ["sleep", "infinity"]
