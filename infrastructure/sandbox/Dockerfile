FROM node:26.15.1-bookworm-slim@sha256:f0998f07e1c8e9b5a537a36d4ca451c4a396716763543034a03d417f437af702 AS node-runtime

FROM mcr.microsoft.com/dotnet/sdk:10.0@sha256:1c547a334138af68cb39bc40ac7cb312d805818994691ac7bd4548340947a0fa

ARG OPENCODE_VERSION=2.6.3
ARG OPENCODE_NPM_SRI=sha512-HPPAYFtAWeoNgLDwrOwIJmfaIJz+cJ+tfbUU2Fq2Cr927E2I2nkPkIAfkMjU+zdUxK2AvGJz6P7FU5wkTAoNAg==
ARG SANDBOX_IMAGE_REVISION=1

LABEL org.opencontainers.image.title="Las Recetas de Mamá development sandbox" \
      org.opencontainers.image.description="Isolated development toolchain; no application or credentials included" \
      com.las-recetas-de-mama.sandbox="true" \
      com.las-recetas-de-mama.component="development-sandbox" \
      org.opencontainers.image.revision="$SANDBOX_IMAGE_REVISION"

ENV HOME=/home/agent \
    DOTNET_CLI_HOME=/home/agent/.dotnet \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1 \
    NUGET_PACKAGES=/home/agent/.nuget/packages \
    NPM_CONFIG_CACHE=/home/agent/.npm \
    XDG_CACHE_HOME=/home/agent/.cache \
    XDG_CONFIG_HOME=/home/agent/.config \
    XDG_DATA_HOME=/home/agent/.local/share \
    PIP_NO_CACHE_DIR=1 \
    PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/share/dotnet

COPY --from=node-runtime /usr/local/ /usr/local/
COPY sandbox-entrypoint.py /usr/local/bin/sandbox-entrypoint.py
COPY verify-sri.py /usr/local/lib/verify-sri.py

RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --no-install-recommends --yes \
        ca-certificates \
        curl \
        git \
        libstdc++6 \
        passwd \
        python3 \
        python3-pip \
        python3-venv \
    && rm -rf /var/lib/apt/lists/* \
    && chmod 0555 /usr/local/bin/sandbox-entrypoint.py /usr/local/lib/verify-sri.py \
    && groupadd --system --gid 10001 agent \
    && useradd --system --uid 10001 --gid agent --create-home --home-dir /home/agent --shell /bin/bash agent \
    && mkdir -p \
        /workspace \
        /home/agent/.cache \
        /home/agent/.config/opencode \
        /home/agent/.dotnet \
        /home/agent/.local/share/opencode \
        /home/agent/.npm \
        /home/agent/.nuget/packages \
        /tmp \
    && chown -R 10001:10001 /workspace /home/agent \
    && curl --fail --location --silent --show-error --proto '=https' --tlsv1.2 \
        --output /tmp/opencode-cli.tgz \
        "https://registry.npmjs.org/@opencode/cli/-/cli-${OPENCODE_VERSION}.tgz" \
    && python3 /usr/local/lib/verify-sri.py "$OPENCODE_NPM_SRI" /tmp/opencode-cli.tgz \
    && NPM_CONFIG_CACHE=/root/.npm npm install --global --no-audit --no-fund \
        --allow-scripts=@opencode/cli /tmp/opencode-cli.tgz \
    && chown -R 10001:10001 /home/agent \
    && rm -rf /root/.npm /root/.cache /home/agent/.npm/* /tmp/opencode-cli.tgz

ENTRYPOINT ["python3", "/usr/local/bin/sandbox-entrypoint.py"]
USER 10001:10001
WORKDIR /workspace

CMD ["sleep", "infinity"]
