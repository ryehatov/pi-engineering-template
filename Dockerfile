ARG BASE_IMAGE=docker.io/sbx/shell-docker-image:latest@sha256:480af6c875caf621f38003f9c64abb2b52c85b0f60f215eb36387ed5109ad4b9
ARG NODE_IMAGE=docker.io/library/node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389
FROM ${NODE_IMAGE} AS node
FROM ${BASE_IMAGE}

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends fd-find ripgrep \
 && rm -rf /var/lib/apt/lists/*

ADD --checksum=sha256:936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88 --chmod=644 \
    https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar /opt/tla2tools/tla2tools.jar

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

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

# pi-verified-goal 0.2.0 writes an empty chunk to short-lived Git processes.
# End stdin without a write when there is no input. Recheck this fix on upgrade.
RUN --network=none file=/home/agent/.pi/agent/npm/node_modules/pi-verified-goal/src/workspace.ts \
 && echo "5c006a26f37adc809ad73da44862520c20cf6912549d1f7adc23e7c304b1f983  $file" | sha256sum -c - \
 && sed -i 's/proc\.stdin\.end(opts\.input ?? "");/proc.stdin.end(opts.input);/' "$file" \
 && pi --version && rg --version

COPY --chown=agent:agent subagent-config.json /home/agent/.pi/agent/extensions/subagent/config.json
COPY --chown=agent:agent pi-context-view.json /home/agent/.pi/agent/extensions/pi-context-view.json
COPY --chown=agent:agent web-search.json pi-fff.json pi-btw.json /home/agent/.pi/agent/
COPY --chown=agent:agent pstack-models.md /home/agent/.agents/pstack-models.md
COPY --chown=agent:agent agent/ /home/agent/.pi/agent/

COPY --from=docker.io/mambaorg/micromamba:2.10.0@sha256:e1476182cd40eb1f7c0cfae4adec9bfd78f3d7f05c61368306abfdc8939c1198 /bin/micromamba /usr/local/bin/micromamba
ENV MAMBA_ROOT_PREFIX=/home/agent/.local/share/mamba

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ=Asia/Tokyo \
    TLA2TOOLS=/opt/tla2tools/tla2tools.jar
