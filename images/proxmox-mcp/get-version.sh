#!/usr/bin/env bash
# Image version = pinned proxmox-mcp-server version from requirements.txt
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version=$(grep '^proxmox-mcp-server==' "${SCRIPT_DIR}/requirements.txt" | cut -d'=' -f3)

if [[ -z "${version}" ]]; then
  echo "ERROR: Could not extract proxmox-mcp-server version from requirements.txt" >&2
  exit 1
fi

echo "${version}"
