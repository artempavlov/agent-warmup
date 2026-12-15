FROM golang:1.27.4-bookworm AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY cmd ./cmd
COPY internal ./internal
RUN CGO_ENABLED=0 go build -trimpath -o /out/agent-warmup ./cmd/agent-warmup

FROM node:24-trixie-slim
ARG CODEX_VERSION=0.177.4
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      ca-certificates cron curl git libsecret-1-0 tzdata \
    && rm -rf /var/lib/apt/lists/*
RUN npm install -g "@openai/codex@${CODEX_VERSION}" && npm cache clean --force
RUN curl -fsSL https://antigravity.google/cli/install.sh -o /root/install-agy.sh \
    && bash /root/install-agy.sh --dir /usr/local/bin \
    && rm -f /root/install-agy.sh

COPY --from=build /out/agent-warmup /usr/local/bin/
COPY docker/config.toml /usr/local/share/agent-warmup/config.toml
COPY --chmod=755 docker/worker.sh /usr/local/bin/agent-warmup-worker
ENV HOME=/home/node
USER node
WORKDIR /home/node
CMD ["agent-warmup-worker"]
