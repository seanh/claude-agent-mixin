# syntax=docker/dockerfile:1.7
ARG VERSION
FROM docker.io/sbx/claude-mixin:${VERSION} AS upstream
FROM scratch
COPY --from=upstream /usr/local/bin/claude /usr/local/bin/claude
COPY managed-settings.json /etc/claude-code/managed-settings.json
