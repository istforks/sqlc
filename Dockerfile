# syntax=docker/dockerfile:1
# The default image contains sqlc. --target tools exports the pinned fork
# executable, retaining the native CGO PostgreSQL parser and static linkage.
ARG TOOL_GO_VERSION=1.27.0

# STEP 1: Build sqlc
FROM golang:1.27.0-bookworm AS builder

COPY . /workspace
WORKDIR /workspace

ARG github_ref
ARG github_sha
ARG version
ENV GITHUB_REF=$github_ref
ENV GITHUB_SHA=$github_sha
ENV VERSION=$version
RUN go run scripts/release.go -docker

FROM golang:${TOOL_GO_VERSION}-bookworm AS tool-builder
ARG SQLC_VERSION=v1.29.0-istforks.1
ENV GOBIN=/out
# Keep CGO enabled: disabling it would select the different WASI parser.
# Match release.go's static linkage and report the fork version, not v1.29.0.
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=1 go install -trimpath \
      -ldflags "-extldflags=-static -X github.com/istforks/sqlc/internal/cmd.version=${SQLC_VERSION}" \
      github.com/istforks/sqlc/cmd/sqlc@${SQLC_VERSION} \
    && go version -m /out/sqlc > /out/build-info.txt

FROM scratch AS tools
COPY --from=tool-builder /out/sqlc /sqlc
COPY --from=tool-builder /out/build-info.txt /build-info.txt
ENTRYPOINT ["/sqlc"]

# STEP 2: Build a tiny image
FROM gcr.io/distroless/base-debian12

COPY --from=builder /workspace/sqlc /workspace/sqlc
ENTRYPOINT ["/workspace/sqlc"]
