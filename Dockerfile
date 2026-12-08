ARG BASE_IMAGE=docker.io/sbx/shell-docker-image:latest@sha256:480af6c875caf621f38003f9c64abb2b52c85b0f60f215eb36387ed5109ad4b9
ARG NODE_IMAGE=docker.io/library/node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389
FROM ${NODE_IMAGE} AS node
FROM ${BASE_IMAGE}

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends fd-find \
 && rm -rf /var/lib/apt/lists/*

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

ARG PI_VERSION=1.8.0
RUN npm install -g --ignore-scripts --no-audit --no-fund "@earendil-works/pi-coding-agent@${PI_VERSION}"

ARG PSTACK_REF=16c0dd4f8ba0b3a56e73216298948df6950f2d55
RUN git init -q /tmp/pstack \
 && git -C /tmp/pstack fetch -q --depth=1 https://github.com/backnotprop/pstack.git "${PSTACK_REF}" \
 && git -C /tmp/pstack checkout -q --detach FETCH_HEAD \
 && mkdir -p /home/agent/.pi/agent/skills/pstack \
 && cd /tmp/pstack \
 && cp -R LICENSE skills/how skills/why skills/tdd skills/benchmark-checklist \
      skills/create-formal-verification-skill skills/maintain-formal-verification-skill \
      skills/statechart /home/agent/.pi/agent/skills/pstack/ \
 && cd / \
 && rm -rf /tmp/pstack

COPY --chown=agent:agent settings.json /home/agent/.pi/agent/settings.json
RUN node -e '\
    const { execFileSync } = require("node:child_process"); \
    const { packages } = require("/home/agent/.pi/agent/settings.json"); \
    for (const entry of packages) { \
      const source = entry.source ?? entry; \
      if (source.startsWith("npm:")) execFileSync("pi", ["install", source], { stdio: "inherit" }); \
    }'

COPY --chown=agent:agent subagent-config.json /home/agent/.pi/agent/extensions/subagent/config.json
COPY --chown=agent:agent pi-context-view.json /home/agent/.pi/agent/extensions/pi-context-view.json
COPY --chown=agent:agent web-search.json pi-fff.json pi-btw.json /home/agent/.pi/agent/

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ=Asia/Tokyo \
    SOLPI_HANDOFF_MODEL=openai/gpt-6-luna \
    SOLPI_JUDGE_MODEL=openai/gpt-6-luna \
    SOLPI_SUMMARY_MODEL=openai/gpt-6-luna
