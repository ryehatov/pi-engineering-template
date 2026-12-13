ARG BASE_IMAGE=docker.io/sbx/shell-docker-image:latest@sha256:480af6c875caf621f38003f9c64abb2b52c85b0f60f215eb36387ed5109ad4b9
ARG NODE_IMAGE=docker.io/library/node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389

FROM scratch AS zig-amd64
ADD --checksum=sha256:3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a \
    https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz /zig.tar.xz
ADD --checksum=sha256:dfa4514e1868803fdf2ae56832c88b9d400094d70ea6bb136b57bcc91af10258 \
    https://github.com/zigtools/zls/releases/download/0.17.0/zls-x86_64-linux.tar.xz /zls.tar.xz

FROM scratch AS zig-arm64
ADD --checksum=sha256:a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795 \
    https://ziglang.org/download/0.17.1/zig-aarch64-linux-0.17.1.tar.xz /zig.tar.xz
ADD --checksum=sha256:0d314f3cab30da770328e1b8c84ab89bb308e56dbc26a85ac82429ff02b44873 \
    https://github.com/zigtools/zls/releases/download/0.17.0/zls-aarch64-linux.tar.xz /zls.tar.xz

FROM zig-${TARGETARCH} AS zig-tools
FROM scratch AS zlint-source
ADD https://github.com/DonIsaac/zlint.git#b71f285733cbf51ae8a8d8bb6f68cea034e053ba /
ADD --checksum=sha256:93147d86a4d3b9773e1df066291d7ec7b4345037c5dab196138ba579f2cc87aa \
    https://codeload.github.com/DonIsaac/smart-pointers/tar.gz/refs/tags/v0.0.5 /archives/smart-pointers.tar.gz
ADD --checksum=sha256:f1cbb5ce1a749d6fd1293c64fd6dd5c406773350422b680a064fe9bff36a4c69 \
    https://codeload.github.com/DonIsaac/chameleon/tar.gz/2741867d7aa2f85b53f5a72a9682233c2825704e /archives/chameleon.tar.gz
ADD --checksum=sha256:71f5daf817a9e2a520fb96f8b6c68f441ce525f2dc5dcb094eb592ca748737d3 \
    https://codeload.github.com/dimdin/zig-recover/tar.gz/c4f7c8b136546be52643f307aacf47495f976559 /archives/recover.tar.gz

FROM ${NODE_IMAGE} AS node
FROM ${BASE_IMAGE}

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends fd-find xz-utils \
 && rm -rf /var/lib/apt/lists/*

RUN --mount=from=zig-tools,target=/mnt/zig-tools \
    mkdir -p /opt/zig /opt/zls \
 && tar --no-same-owner -xJf /mnt/zig-tools/zig.tar.xz -C /opt/zig --strip-components=1 \
 && ln -s /opt/zig/zig /usr/local/bin/zig \
 && tar --no-same-owner -xJf /mnt/zig-tools/zls.tar.xz -C /opt/zls zls LICENSE \
 && ln -s /opt/zls/zls /usr/local/bin/zls \
 && zig version && zls --version

RUN --network=none --mount=from=zlint-source,target=/tmp/zlint,rw --mount=type=cache,target=/root/.cache/zig \
    cd /tmp/zlint \
 && export ZIG_GLOBAL_CACHE_DIR=/root/.cache/zig \
 && for archive in archives/*.tar.gz; do \
        dir=${archive%.tar.gz}; \
        tar --no-same-owner -xf "$archive" --one-top-level="$dir" --strip-components=1 \
        && zig fetch "$dir" || exit 1; \
    done \
 && zig build --release=safe -Dcpu=baseline -Dversion=0.10.0+b71f285 \
 && install -m 755 zig-out/bin/zlint /usr/local/bin/zlint \
 && install -Dm644 LICENSE /usr/local/share/licenses/zlint/LICENSE \
 && zlint --version

ADD --checksum=sha256:936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 --chmod=644 \
    https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar /opt/tla2tools/tla2tools.jar

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

# sol-pi-v2-exp's root package is v1. Pi loads the v2/pi subdirectory.
ARG SOL_PI_REF=79550de06938016712f8f3674543d8f1fdaf7521
RUN git init -q /opt/sol-pi \
 && git -C /opt/sol-pi fetch -q --depth=1 https://github.com/NVlabs/SoL-Pi.git "${SOL_PI_REF}" \
 && git -C /opt/sol-pi checkout -q --detach FETCH_HEAD \
 && rm -rf /opt/sol-pi/.git

USER agent

ARG PI_VERSION=1.10.0
RUN --mount=type=cache,target=/home/agent/.npm,uid=1000,gid=1000 \
    npm install -g --ignore-scripts --no-audit --no-fund "@earendil-works/pi-coding-agent@${PI_VERSION}"

COPY --chown=agent:agent settings.json /home/agent/.pi/agent/settings.json
RUN --mount=type=cache,target=/home/agent/.npm,uid=1000,gid=1000 \
    sources="$(jq -r '.packages[] | .source? // .' /home/agent/.pi/agent/settings.json)" \
 && printf '%s\n' "$sources" | sed -n 's/^npm://p' \
    | xargs -r npm install --prefix /home/agent/.pi/agent/npm --save-exact --legacy-peer-deps --no-audit --no-fund \
 && printf '%s\n' "$sources" | sed -n '/^git:/p' | xargs -r -n 1 pi install

COPY --chown=agent:agent subagent-config.json /home/agent/.pi/agent/extensions/subagent/config.json
COPY --chown=agent:agent pi-context-view.json /home/agent/.pi/agent/extensions/pi-context-view.json
COPY --chown=agent:agent web-search.json pi-fff.json pi-btw.json /home/agent/.pi/agent/
COPY --chown=agent:agent pstack-models.md /home/agent/.agents/pstack-models.md
COPY --chown=agent:agent pi-agent-context.md /home/agent/.pi/agent/AGENTS.md
COPY --chown=agent:agent autonomous-development.md /home/agent/.pi/agent/autonomous-development.md
COPY --chown=agent:agent develop.ts /home/agent/.pi/agent/extensions/develop.ts

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ=Asia/Tokyo \
    TLA2TOOLS=/opt/tla2tools/tla2tools.jar \
    SOLPI_SUMMARY_MODEL=openai-codex/gpt-6.2-sol
