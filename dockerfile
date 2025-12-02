# FACTOR (FACT0RN) full node – binary release
# Base OS: Ubuntu 24.04

FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Minimal runtime tools
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates \
      wget \
      tar && \
    rm -rf /var/lib/apt/lists/*

# FACTOR release tarball (Linux x86_64)
# You can override this at build time with:
#   --build-arg FACTOR_DOWNLOAD_URL=...
ARG FACTOR_DOWNLOAD_URL="https://github.com/ProjectFactor/FACTOR/releases/download/v5.2.69/factorn-13178c06ea40-x86_64-linux-gnu.tar.gz"

WORKDIR /opt/factorn

# Download and unpack the release
RUN wget -O factorn.tar.gz "${FACTOR_DOWNLOAD_URL}" && \
    tar -xzf factorn.tar.gz --strip-components=1 && \
    rm factorn.tar.gz

# Put daemon and CLI on PATH
# (Tarball layout is assumed: bin/factornd, bin/factorn-cli)
RUN ln -s /opt/factorn/bin/factornd /usr/local/bin/factornd && \
    ln -s /opt/factorn/bin/factorn-cli /usr/local/bin/factorn-cli

# Create unprivileged user
RUN useradd -ms /bin/bash factor

# Data directory for blockchain + config
RUN mkdir -p /data && chown -R factor:factor /data
VOLUME ["/data"]

# Ports:
EXPOSE 8333 30030

USER factor
WORKDIR /opt/factorn/bin/

# Default: run mainnet node, logging to stdout, with /data as datadir
# Place your factorn.conf inside the /data volume.
ENTRYPOINT ["factornd"]
