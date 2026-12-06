FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential ca-certificates curl git jq libssl-dev pkg-config \
    python3 python3-pip python3-venv \
    && rm -rf /var/lib/apt/lists/*
USER vscode
WORKDIR /workspaces
