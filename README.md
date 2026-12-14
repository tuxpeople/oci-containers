# OCI Containers 🐳

Zentrale Container-Registry für alle meine OCI-Images. Gebaut mit Best Practices für Security, Qualität und Wartbarkeit.

## 🎯 Features

- ✅ **Hadolint** - Dockerfile Linting
- ✅ **Trivy** - Vulnerability Scanning mit SARIF Upload
- ✅ **Cosign** - Keyless Image Signing
- ✅ **SBOM & Provenance** - Supply Chain Security
- ✅ **Multi-Arch** - AMD64 & ARM64 Support
- ✅ **Auto-Tagging** - Semantic Versioning via Git Tags
- ✅ **Goss Testing** - Mandatory Runtime Validation
- ✅ **Renovate** - Automatische Dependency Updates
- ✅ **Dual Registry** - GHCR + Docker Hub

## 📦 Verfügbare Images

<!-- Generated from the Dockerfile labels, run: python3 .github/scripts/render-image-table.py -->
<!-- images-table:start -->
| Image | Description | Registries |
|-------|-------------|------------|
| [ansible](./images/ansible) | Ansible automation container with Kerberos support | [GHCR](https://ghcr.io/tuxpeople/ansible) • [Docker Hub](https://hub.docker.com/r/tdeutsch/ansible) |
| [buildah_rootless](./images/buildah_rootless) | buildah configured for rootless builds (chroot isolation, vfs storage) | [GHCR](https://ghcr.io/tuxpeople/buildah_rootless) • [Docker Hub](https://hub.docker.com/r/tdeutsch/buildah_rootless) |
| [busycurl](./images/busycurl) | busybox 1.38 (musl) with a static curl | [GHCR](https://ghcr.io/tuxpeople/busycurl) • [Docker Hub](https://hub.docker.com/r/tdeutsch/busycurl) |
| [debugcontainer](./images/debugcontainer) | Debug container with networking, storage, performance and Kubernetes tools | [GHCR](https://ghcr.io/tuxpeople/debugcontainer) • [Docker Hub](https://hub.docker.com/r/tdeutsch/debugcontainer) |
| [example-app](./images/example-app) | Example application container | [GHCR](https://ghcr.io/tuxpeople/example-app) • [Docker Hub](https://hub.docker.com/r/tdeutsch/example-app) |
| [imgpkg](./images/imgpkg) | Carvel imgpkg CLI on a distroless static base | [GHCR](https://ghcr.io/tuxpeople/imgpkg) • [Docker Hub](https://hub.docker.com/r/tdeutsch/imgpkg) |
| [jdownloader-headless](./images/jdownloader-headless) | JDownloader 2 without GUI, controlled via MyJDownloader | [GHCR](https://ghcr.io/tuxpeople/jdownloader-headless) • [Docker Hub](https://hub.docker.com/r/tdeutsch/jdownloader-headless) |
| [proxmox-mcp](./images/proxmox-mcp) | MCP server for Proxmox VE (proxmox-mcp-server from PyPI), stdio | [GHCR](https://ghcr.io/tuxpeople/proxmox-mcp) • [Docker Hub](https://hub.docker.com/r/tdeutsch/proxmox-mcp) |
| [linkding-mcp](./images/linkding-mcp) | Read-only by default MCP server for Linkding bookmarks | [GHCR](https://ghcr.io/tuxpeople/linkding-mcp) • [Docker Hub](https://hub.docker.com/r/tdeutsch/linkding-mcp) |
| [python-k8s-runner](./images/python-k8s-runner) | Minimal distroless Python runtime for scripts mounted from outside | [GHCR](https://ghcr.io/tuxpeople/python-k8s-runner) • [Docker Hub](https://hub.docker.com/r/tdeutsch/python-k8s-runner) |
| [semaphore-extended](./images/semaphore-extended) | Semaphore UI for Ansible with additional CLI tools (gh), without Terraform and OpenTofu | [GHCR](https://ghcr.io/tuxpeople/semaphore-extended) • [Docker Hub](https://hub.docker.com/r/tdeutsch/semaphore-extended) |
| [tcp-proxy](./images/tcp-proxy) | Relay TCP connections to another host and port with socat | [GHCR](https://ghcr.io/tuxpeople/tcp-proxy) • [Docker Hub](https://hub.docker.com/r/tdeutsch/tcp-proxy) |
| [tinysyslog](./images/tinysyslog) | Tiny syslog server (TCP/UDP 5140) that logs to stdout, on a distroless static base | [GHCR](https://ghcr.io/tuxpeople/tinysyslog) • [Docker Hub](https://hub.docker.com/r/tdeutsch/tinysyslog) |
<!-- images-table:end -->

## 🚀 Neues Image hinzufügen

### 1. Verzeichnis erstellen

```bash
mkdir -p images/my-app
cd images/my-app
```

### 2. Dockerfile erstellen

```dockerfile
FROM alpine:3.19

# OCI Labels (ALLE PFLICHT!)
LABEL org.opencontainers.image.title="my-app"
LABEL org.opencontainers.image.description="Meine App"
LABEL org.opencontainers.image.vendor="tuxpeople"
LABEL org.opencontainers.image.source="https://github.com/tuxpeople/oci-containers"

RUN apk add --no-cache bash curl

USER 1000

CMD ["sleep", "infinity"]
```

### 3. README.md erstellen

```markdown
# my-app

Beschreibung deiner App.

## Usage

\`\`\`bash
docker run -it ghcr.io/tuxpeople/my-app:latest
\`\`\`
```

### 4. Goss Tests erstellen (PFLICHT)

Erstelle `goss.yaml` für automatische Tests:

```yaml
package:
  bash:
    installed: true

command:
  bash --version:
    exit-status: 0
```

**Wichtig:** Container muss für Tests laufen:

```dockerfile
CMD ["sleep", "infinity"]  # Nicht CMD ["/bin/bash"]!
```

### 5. Image-Tabelle aktualisieren

Die Tabelle unter „Verfügbare Images“ wird aus dem Label `org.opencontainers.image.description` der Dockerfiles generiert. Der PR-Check schlägt fehl, wenn sie veraltet ist:

```bash
python3 .github/scripts/render-image-table.py
```

### 6. Commit & Push

```bash
git add images/my-app
git commit -m "feat(my-app): add new container image"
git push
```

Der Workflow erkennt automatisch neue Images und baut sie.

## 🔐 Security

### Vulnerability Scanning

Jedes Image wird mit Trivy gescannt:
- **CRITICAL & HIGH** Vulnerabilities werden gemeldet
- Nur CVEs, für die es einen Fix gibt (`ignore-unfixed`)
- Ergebnisse werden zu GitHub Security hochgeladen
- SARIF Format für Code Scanning Integration
- Ausnahmen pro Image in `images/<name>/.trivyignore.yaml` oder `.trivyignore`

### Image Signing

Alle Images werden mit Cosign (keyless) signiert. Die Pipeline prüft die Signatur direkt nach dem Signieren.

```bash
# Verify image signature (nur Signaturen aus dem Build-Workflow dieses Repos auf main)
cosign verify \
  --certificate-identity="https://github.com/tuxpeople/oci-containers/.github/workflows/build-release.yml@refs/heads/main" \
  --certificate-oidc-issuer="https://token.actions.githubusercontent.com" \
  ghcr.io/tuxpeople/my-app:latest
```

### SBOM & Provenance

- Signierte Build Provenance und SBOM (SPDX) als GitHub Attestations, auch in GHCR abgelegt
- Zusätzlich die (unsignierte) SBOM und Provenance von Docker Buildx im Image Index

```bash
# Provenance prüfen
gh attestation verify oci://ghcr.io/tuxpeople/my-app:latest --owner tuxpeople

# SBOM prüfen
gh attestation verify oci://ghcr.io/tuxpeople/my-app:latest --owner tuxpeople \
  --predicate-type https://spdx.dev/Document/v2.3
```

### Aufräumen (GHCR)

`cleanup-packages.yml` räumt monatlich alle Packages auf (mit dem Workflow `ghcr-cleanup.yml` aus [tuxpeople/shared](https://github.com/tuxpeople/shared)):

- Images alter Releases (z.B. `1.2.3`), älter als 36 Monate. Die Tags des aktuellen Releases werden jede Nacht neu gebaut und erreichen dieses Alter nie.
- Versionen ohne Tag, `sha-*` Tags und verwaiste Signaturen/Attestations, älter als 12 Monate
- `latest`, `main` und `nightly` werden nie gelöscht

Die Fristen und geschützten Tags sind Inputs des zentralen Workflows (`tag-retention`, `untagged-retention`, `keep-tags`) und lassen sich beim Aufruf überschreiben. Multi-Arch Images bleiben intakt. Manuell gestartet läuft der Workflow standardmässig als Dry Run.

## 🔄 Versioning & Updates

### Automatisches Versioning (Conventional Commits)

Die Pipeline erstellt **automatisch** Versionen basierend auf Commit Messages:

| Commit Type | Version Bump | Beispiel |
|-------------|--------------|----------|
| `fix(my-app): ...` | **Patch** | 1.0.0 → 1.0.1 |
| `feat(my-app): ...` | **Minor** | 1.0.0 → 1.1.0 |
| `feat(my-app)!: ...` | **Major** | 1.0.0 → 2.0.0 |
| `BREAKING CHANGE:` | **Major** | 1.0.0 → 2.0.0 |

**Beispiel:**

```bash
# Fix erstellt v1.0.1
git commit -m "fix(my-app): fix startup script"
git push

# Feature erstellt v1.1.0
git commit -m "feat(my-app): add health endpoint"
git push

# Breaking Change erstellt v2.0.0
git commit -m "feat(my-app)!: change API schema

BREAKING CHANGE: API endpoint /v1 removed"
git push
```

**Erstes Release:** Erster Commit erstellt automatisch `v0.1.0`

### Image Tags

Bei Release `my-app-v1.2.3` entstehen automatisch:
- `my-app:latest` (neueste stabile Version)
- `my-app:1.2.3` (full version)
- `my-app:1.2` (minor - floating)
- `my-app:1` (major - floating)

Bei Push zu `main` (ohne Release):
- `my-app:main` (bleeding edge vom main branch)
- `my-app:sha-abc1234` (commit hash)

Scheduled Builds (nightly):
- `my-app:nightly`
- `my-app:latest`, `my-app:1.2.3`, `my-app:1.2`, `my-app:1` werden für die zuletzt veröffentlichte Version neu gebaut (neues Base Image)

**Wichtig:** 
- `:latest` = Neueste **stabile** Version (Releases, nightly neu gebaut)
- `:main` = Neuester **main** Branch (vor dem Push mit Goss auf amd64 getestet)
- `:1` und `:1.2` sind **floating tags** (werden bei neueren Versionen überschrieben)

### Dependency Updates via Renovate

Renovate überwacht automatisch:
- Base Images (z.B. `alpine:3.19` → `alpine:3.20`)
- GitHub Actions (per Commit-SHA gepinnt)
- Dependencies in Dockerfiles und `requirements.txt`
- Mit `# renovate: datasource=… depName=…` annotierte Versionen in Workflows und Dockerfiles

Patch-, Minor- und Digest-Updates werden automatisch gemergt, sobald die PR-Checks (Hadolint, Build, Trivy, Goss) grün sind. Major-Updates brauchen ein Review. Neue Releases von PyPI und GitHub werden erst nach 3 Tagen vorgeschlagen.

### Manuelles Release (Optional)

Falls du explizit eine Version setzen willst:

```bash
git tag my-app-v1.2.3
git push --tags
```

## 🏗️ Build-Matrix

Die Pipeline baut automatisch nur geänderte Images:

- **On Push**: Nur Images in geänderten Ordnern
- **On Schedule**: Alle Images (nightly)
- **On Manual**: Alle Images

## 📋 Workflow-Übersicht

### Build & Release (`build-release.yml`)

```
1. Detect Changes  ─→  2. Hadolint  ─→  3. Version berechnen
                                           │
                                           ↓
                       4. Build amd64 + Goss Tests + Trivy (Tabelle)
                                           │  (schlägt ein Test fehl: nichts wird veröffentlicht)
                                           ↓
                       5. Push Multi-Arch nach GHCR + Docker Hub
                                           │
                                           ↓
                       6. Trivy SARIF  ─→  7. Cosign Sign  ─→  8. Git-Tag + Release
```

Nightly-Builds bauen die zuletzt veröffentlichte Version neu und aktualisieren dabei auch `latest` und die Versions-Tags, damit Base-Image-Updates bei allen ankommen.

### PR Validation (`pr-validate.yml`)

```
1. Detect Changes  ─→  2. Hadolint  ─→  3. Build (no push)
                                           │
                                           ↓
                                      4. Trivy Scan
                                           │
                                           ↓
                                      5. Goss Tests (optional)
```

## 🛠️ Lokale Entwicklung

### Build lokal

```bash
docker build -t my-app:test ./images/my-app
```

### Test mit Goss

```bash
# Install dgoss
curl -L https://raw.githubusercontent.com/goss-org/goss/master/extras/dgoss/dgoss -o /usr/local/bin/dgoss
chmod +x /usr/local/bin/dgoss

# Run tests
GOSS_FILE=images/my-app/goss.yaml dgoss run my-app:test
```

### Lint Dockerfile

```bash
docker run --rm -i hadolint/hadolint < images/my-app/Dockerfile
```

### Scan mit Trivy

```bash
trivy image my-app:test
```

## 📚 Dokumentation

- [Hadolint Rules](https://github.com/hadolint/hadolint#rules)
- [Trivy Documentation](https://aquasecurity.github.io/trivy/)
- [Cosign Documentation](https://docs.sigstore.dev/cosign/overview/)
- [Goss Documentation](https://github.com/goss-org/goss/blob/master/docs/manual.md)

## 🔧 Secrets Configuration

Folgende Secrets müssen in GitHub konfiguriert sein:

| Secret | Beschreibung | Erforderlich |
|--------|--------------|--------------|
| `DOCKERHUB_TOKEN` | Docker Hub Access Token | Ja |
| `GITHUB_TOKEN` | Automatisch verfügbar | Automatisch |

Setup:
1. GitHub → Settings → Secrets and variables → Actions
2. "New repository secret"
3. Name: `DOCKERHUB_TOKEN`
4. Value: Dein Docker Hub Token

## 📝 Best Practices

### Commit Messages (PFLICHT!)

**ALLE Commits MÜSSEN** [Conventional Commits](https://www.conventionalcommits.org/) folgen!

```bash
<type>(<scope>): <subject>
```

**Warum:** Commit Messages steuern automatisches Versioning:
- `feat:` → Minor bump (1.0.0 → 1.1.0)
- `fix:` → Patch bump (1.0.0 → 1.0.1)  
- `feat!:` → Major bump (1.0.0 → 2.0.0)
- `docs:`, `ci:`, `test:`, `refactor:` → Kein bump

**Beispiele:**
```bash
feat(nginx): add custom error pages
fix(postgres): correct healthcheck timeout
chore(deps): update alpine to 3.20
```

Mehr Details: [CONTRIBUTING.md](CONTRIBUTING.md)

### Dockerfile

- ✅ Immer spezifische Tags verwenden (`alpine:3.19` statt `alpine:latest`)
- ✅ Non-root User verwenden
- ✅ Multi-stage builds: Compiler und `-dev` Pakete nur in der Build-Stage (kleineres Image, deutlich weniger Trivy-Treffer, siehe [images/ansible](images/ansible/Dockerfile))
- ✅ Layer caching optimieren
- ✅ `.dockerignore` verwenden

### Security

- ✅ Regelmässig Base Images updaten
- ✅ Trivy Scans beachten
- ✅ Minimale Packages installieren
- ✅ Secrets nie ins Image hardcoden

### Testing

- ✅ **Goss Tests für alle Images** - Keine Ausnahmen ohne Begründung
- ✅ Health Checks definieren
- ✅ Container muss laufen: `CMD ["sleep", "infinity"]`
- ✅ Lokal testen vor Push

## 🐛 Troubleshooting

### Build failed - Hadolint

```bash
# Lokal prüfen
hadolint images/my-app/Dockerfile

# Regel ignorieren (falls notwendig)
# Füge zu .hadolint.yaml hinzu:
ignored:
  - DL3018
```

### Build failed - Trivy

```bash
# Lokal scannen
trivy image my-app:test

# Vulnerability ignorieren (nur wenn gerechtfertigt)
# Erstelle images/my-app/.trivyignore:
CVE-2024-1234
```

Für pfadbasierte Ausnahmen (z.B. Secret-Fehlalarme) gibt es `images/my-app/.trivyignore.yaml`, siehe [images/ansible/.trivyignore.yaml](images/ansible/.trivyignore.yaml). Ist sie vorhanden, wird sie statt `.trivyignore` verwendet.

### Image nicht signiert

```bash
# Check Cosign logs in GitHub Actions
# Stelle sicher dass GITHUB_TOKEN Permissions korrekt sind
```

## 📊 Status

![Build Status](https://github.com/tuxpeople/oci-containers/workflows/Build%20&%20Release/badge.svg)

## 🤝 Contributing

1. Fork das Repo
2. Erstelle einen Feature Branch
3. Committe deine Änderungen
4. Push den Branch
5. Öffne einen Pull Request

## 📄 License

MIT License - siehe [LICENSE](LICENSE) file
