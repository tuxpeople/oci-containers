# Linkding MCP

Container für den [Linkding MCP Server](https://github.com/si-essence/linkding-mcp) (MIT).
Bietet 26 MCP-Tools für Bookmarks, Tags, Bundles, Assets und das Benutzerprofil.

- Streamable HTTP auf Port 3000 (`/mcp`), alternativ stdio.
- Non-root (UID/GID 1000), Multi-Arch (AMD64/ARM64).
- Healthcheck unter `/health`; Schreibzugriffe sind standardmässig deaktiviert.

## Verwendung

```bash
export LINKDING_API_TOKEN  # vorher lokal aus dem Secret Store setzen
docker run --rm -p 127.0.0.1:3000:3000 \
  -e LINKDING_URL=https://linkding.example.com \
  -e LINKDING_API_TOKEN \
  ghcr.io/tuxpeople/linkding-mcp:git-0e8bb0b7c845cc17f038c1ad9aff2195594b3457
```

Der MCP-Client verbindet sich mit `http://127.0.0.1:3000/mcp`.
Linkding API-Token unter Settings → Integrations erstellen.
Der Upstream-HTTP-Transport besitzt **keine Client-Authentifizierung**.
Nicht ungeschützt im Netzwerk oder Internet veröffentlichen.
Der Healthcheck prüft den MCP-Prozess, nicht die Erreichbarkeit oder Authentifizierung von Linkding.

| Variable | Standard | Beschreibung |
|---|---|---|
| `LINKDING_URL` | — | Linkding-Basis-URL (ohne `/api`) |
| `LINKDING_API_TOKEN` | — | Linkding API-Token |
| `LINKDING_ALLOW_WRITES` | false | Schreibzugriffe explizit aktivieren |
| `MCP_TRANSPORT` | http | http oder stdio |
| `PORT` | 3000 | HTTP-Port |

Bei stdio den Container mit `-i`, `-e MCP_TRANSPORT=stdio` und `--no-healthcheck` starten.

## Versionierung und Build

Der Upstream hat noch keine Releases. `get-version.sh` enthält daher den
geprüften vollständigen Upstream-Commit als `git-<commit>`-Version.
Die Golden Pipeline übergibt diese Version als `VERSION` an den Docker-Build
und publiziert den entsprechenden Tag. Kein unkontrolliertes Upgrade auf Upstream-HEAD.
Neue Upstream-Commits müssen geprüft und der Pin in `get-version.sh` aktualisiert werden.
Renovate verwaltet die Node-Basisimages; der Upstream-Pin wird manuell gepflegt.
Nightly-Builds aktualisieren die Basis des gepinnten Quellcodes.

```bash
cd images/linkding-mcp
docker build --build-arg VERSION="$(bash get-version.sh)" -t linkding-mcp:test .
GOSS_FILE=goss.yaml dgoss run linkding-mcp:test
```

Beim Build laufen die Upstream-Tests ohne Linkding-Zugang; Goss prüft zusätzlich
den HTTP-Endpunkt auf Port 3000 und den Non-root-User unabhängig vom Socket-Typ. Für einen vollständigen
Integrationstest wird eine separate Linkding-Instanz benötigt.
