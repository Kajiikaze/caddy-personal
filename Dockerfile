# syntax=docker/dockerfile:1
ARG BUILDER_IMAGE=caddy:2-builder
ARG RUNTIME_IMAGE=caddy:2-alpine

FROM --platform=$BUILDPLATFORM ${BUILDER_IMAGE} AS builder

ARG TARGETOS
ARG TARGETARCH
ARG CADDY_VERSION=latest
ARG CADDY_L4_REF=
ARG CLOUDFLARE_REF=

RUN set -eu; \
    L4_SPEC="github.com/mholt/caddy-l4"; \
    CF_SPEC="github.com/caddy-dns/cloudflare"; \
    if [ -n "${CADDY_L4_REF}" ]; then L4_SPEC="${L4_SPEC}@${CADDY_L4_REF}"; fi; \
    if [ -n "${CLOUDFLARE_REF}" ]; then CF_SPEC="${CF_SPEC}@${CLOUDFLARE_REF}"; fi; \
    CGO_ENABLED=0 GOOS="${TARGETOS}" GOARCH="${TARGETARCH}" \
    xcaddy build "${CADDY_VERSION}" \
      --with "${L4_SPEC}" \
      --with "${CF_SPEC}"

FROM ${RUNTIME_IMAGE}
COPY --from=builder /usr/bin/caddy /usr/bin/caddy
