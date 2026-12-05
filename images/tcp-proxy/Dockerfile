# tcp-proxy - relay TCP connections to another host and port with socat
# Based on https://github.com/hpello/tcp-proxy-docker

FROM alpine:3.25.0@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc

# OCI Labels
LABEL org.opencontainers.image.title="tcp-proxy"
LABEL org.opencontainers.image.description="Relay TCP connections to another host and port with socat"
LABEL org.opencontainers.image.vendor="tuxpeople"
LABEL org.opencontainers.image.source="https://github.com/tuxpeople/oci-containers"

# hadolint ignore=DL3018
RUN apk upgrade --no-cache && \
    apk add --no-cache socat && \
    adduser -D -u 1001 appuser

COPY tcp-proxy.sh /usr/local/bin/tcp-proxy

USER 1001

# No CMD ["sleep", "infinity"]: the container is a service that needs a
# target; test.sh starts it against a test backend instead of using Goss
ENTRYPOINT ["/usr/local/bin/tcp-proxy"]
