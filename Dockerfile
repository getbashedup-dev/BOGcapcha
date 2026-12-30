

FROM golang:1.27.5-bookworm

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH="/root/.cargo/bin:${PATH}"
ENV BIND=":10000"

# Install Node.js and the compression tools
RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    git \
    gzip \
    zstd \
    brotli \
    gnupg \
    && mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
       | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_22.x nodistro main" \
       > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Rust and the WebAssembly compilation target
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
    | sh -s -- -y --profile minimal \
    && rustup target add wasm32-unknown-unknown

WORKDIR /app

COPY . .

# Build Anubis and its assets
RUN make build

EXPOSE 10000

CMD ["./var/anubis"]

