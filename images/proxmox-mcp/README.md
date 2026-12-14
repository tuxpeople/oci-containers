# proxmox-mcp

MCP server for Proxmox VE: [proxmox-mcp-server](https://github.com/GethosTheWalrus/proxmox-mcp)
from PyPI, pinned in `requirements.txt`.

Upstream publishes only the PyPI package; Docker's `mcp/proxmox` image has no
version tags. This image exists so the server can run as an
[mcp-hub](https://mcp-hub.ni-c.de) sandbox with a pinned, scanned and signed
version.

## Features

- **proxmox-mcp-server** at the version in `requirements.txt` (Renovate)
- **stdio transport**, the command is `proxmox-mcp-server`
- **Multi-stage build**: only the virtualenv reaches the runtime image, pip removed
- **Non-root user** `mcp` (UID 1000), works with a read-only root filesystem
- Python 3.13 (Debian slim), security updates applied at build time

## Versioning

Software versioning: the image tag is the proxmox-mcp-server version
(`get-version.sh` reads it from `requirements.txt`).

## Usage

The default command only keeps the container alive (Goss tests); pass the
server as command.

### mcp-hub sandbox

```json
"proxmox": {
  "type": "docker",
  "image": "ghcr.io/tuxpeople/proxmox-mcp:1.4.4",
  "command": ["proxmox-mcp-server"],
  "network": "mcp-sandbox",
  "env": {
    "PROXMOX_HOST": "pve.example.net",
    "PROXMOX_PORT": "8006",
    "PROXMOX_USER": "mcp@pve",
    "PROXMOX_TOKEN_NAME": "claude",
    "PROXMOX_VERIFY_SSL": "true",
    "PROXMOX_READ_ONLY": "true",
    "PROXMOX_DISABLE_RAW_API": "true"
  },
  "secretsFrom": "proxmox"
}
```

`PROXMOX_TOKEN_VALUE` comes from the secret set. All variables: upstream
[README](https://github.com/GethosTheWalrus/proxmox-mcp#configuration).

### Docker

```bash
docker run -i --rm --read-only \
  -e PROXMOX_HOST=pve.example.net -e PROXMOX_USER=mcp@pve \
  -e PROXMOX_TOKEN_NAME=claude -e PROXMOX_TOKEN_VALUE=... \
  -e PROXMOX_READ_ONLY=true \
  ghcr.io/tuxpeople/proxmox-mcp:1.4.4 proxmox-mcp-server
```

## Notes

- `PROXMOX_READ_ONLY=true` blocks every non-GET API call;
  `PROXMOX_DISABLE_RAW_API=true` disables the generic `proxmox_api_raw` tool.
- Without the `router` extra: `TOOL_ROUTING` (semantic routing via fastembed)
  is not available.
