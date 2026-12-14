ARG BASE_IMAGE=docker.io/sbx/shell-docker-image:latest@sha256:480af6c875caf621f38003f9c64abb2b52c85b0f60f215eb36387ed5109ad4b9
ARG NODE_IMAGE=docker.io/library/node:26.14.0-trixie-slim@sha256:0266f6c9d930c7e62881a56f737231ea23fc02b0e96703da0784a09032f71389

FROM scratch AS zig-amd64
ADD --checksum=sha256:3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a \
    https://ziglang.org/download/0.17.1/zig-x86_64-linux-0.17.1.tar.xz /zig.tar.xz
ADD --checksum=sha256:dfa4514e1868803fdf2ae56832c88b9d400094d70ea6bb136b57bcc91af10258 \
    https://github.com/zigtools/zls/releases/download/0.17.0/zls-x86_64-linux.tar.xz /zls.tar.xz
ADD --checksum=sha256:797beeb1244d07a6887942f85b32b5c03339c5a69adbb24ffa6ca747eb6bd5e4 --chmod=644 \
    https://github.com/leanprover/elan/releases/download/v4.5.0/elan-x86_64-unknown-linux-gnu.tar.gz /elan.tar.gz
ADD --checksum=sha256:7289597a44543246c9227b8cae501767e095ce17f6d448b95fc4a8dc97268f6d --chmod=644 \
    https://github.com/leanprover/lean4/releases/download/v4.35.0/lean-4.35.0-linux.tar.zst /lean.tar.zst

FROM scratch AS zig-arm64
ADD --checksum=sha256:a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795 \
    https://ziglang.org/download/0.17.1/zig-aarch64-linux-0.17.1.tar.xz /zig.tar.xz
ADD --checksum=sha256:0d314f3cab30da770328e1b8c84ab89bb308e56dbc26a85ac82429ff02b44873 \
    https://github.com/zigtools/zls/releases/download/0.17.0/zls-aarch64-linux.tar.xz /zls.tar.xz
ADD --checksum=sha256:bcbd317af7c5b6a14c55cbaa601045f4bd2513ec36ae38cc0764bd894e270695 --chmod=644 \
    https://github.com/leanprover/elan/releases/download/v4.5.0/elan-aarch64-unknown-linux-gnu.tar.gz /elan.tar.gz
ADD --checksum=sha256:c8f0f8a3920e839718b1343e6781fd80a3e9b1024fbcd7078eb30f54e806b028 --chmod=644 \
    https://github.com/leanprover/lean4/releases/download/v4.35.0/lean-4.35.0-linux_aarch64.tar.zst /lean.tar.zst

FROM zig-${TARGETARCH} AS zig-tools
FROM scratch AS zlint-source
ADD https://github.com/DonIsaac/zlint.git#b71f285733cbf51ae8a8d8bb6f68cea034e053ba /
ADD --checksum=sha256:93147d86a4d3b9773e1df066291d7ec7b4345037c5dab196138ba579f2cc87aa \
    https://codeload.github.com/DonIsaac/smart-pointers/tar.gz/refs/tags/v0.0.5 /archives/smart-pointers.tar.gz
ADD --checksum=sha256:f1cbb5ce1a749d6fd1293c64fd6dd5c406773350422b680a064fe9bff36a4c69 \
    https://codeload.github.com/DonIsaac/chameleon/tar.gz/2741867d7aa2f85b53f5a72a9682233c2825704e /archives/chameleon.tar.gz
ADD --checksum=sha256:71f5daf817a9e2a520fb96f8b6c68f441ce525f2dc5dcb094eb592ca748737d3 \
    https://codeload.github.com/dimdin/zig-recover/tar.gz/c4f7c8b136546be52643f307aacf47495f976559 /archives/recover.tar.gz

FROM scratch AS zean-source
ADD https://github.com/okcontract/zean.git#786dc6bf87afe55f49877adf85d7b6c834c107a0 /

FROM ${BASE_IMAGE} AS zig-source
USER root
WORKDIR /opt/zig-source

# Zean requires a clean Git checkout at this exact revision.
RUN revision=be248cc1fdc3cc654f9ec8ba68514bcb93b204fe \
 && git init -q \
 && for attempt in 1 2 3; do \
        git -c http.version=HTTP/1.1 -c http.lowSpeedLimit=1024 -c http.lowSpeedTime=60 \
            fetch --depth=1 --no-tags https://codeberg.org/ziglang/zig.git "$revision" && break; \
        [ "$attempt" -lt 3 ] || exit 1; \
        sleep "$attempt"; \
    done \
 && git checkout -q --detach FETCH_HEAD \
 && test "$(git rev-parse HEAD)" = "$revision"

FROM ${NODE_IMAGE} AS node
FROM ${BASE_IMAGE} AS zig-runtime

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends fd-find ripgrep xz-utils zstd \
 && rm -rf /var/lib/apt/lists/*

RUN --mount=from=zig-tools,target=/mnt/zig-tools \
    mkdir -p /opt/zig /opt/zls \
 && tar --no-same-owner -xJf /mnt/zig-tools/zig.tar.xz -C /opt/zig --strip-components=1 \
 && ln -s /opt/zig/zig /usr/local/bin/zig \
 && tar --no-same-owner -xJf /mnt/zig-tools/zls.tar.xz -C /opt/zls zls LICENSE \
 && ln -s /opt/zls/zls /usr/local/bin/zls \
 && zig version && zls --version

FROM zig-runtime AS zean-build
RUN apt-get update \
 && apt-get install -y --no-install-recommends build-essential cmake libclang-22-dev liblld-22-dev llvm-22-dev ninja-build \
 && rm -rf /var/lib/apt/lists/*

COPY --from=zean-source / /opt/zean/
RUN --network=none --mount=from=zig-source,source=/opt/zig-source,target=/mnt/zig-source \
    cd /opt/zean \
 && GIT_OPTIONAL_LOCKS=0 zig build -j2 toolchain -Doptimize=safe -- \
      --zig-tree /mnt/zig-source --bootstrap /opt/zig/zig \
      --llvm-prefix /usr/lib/llvm-22 --lld-prefix /usr/lib/llvm-22 \
      --fresh-air --jobs 2 --output /tmp/zean-toolchain \
 && zig build -j2 standalone -Doptimize=safe -Dtoolchain-report=/tmp/zean-toolchain/report.json --prefix /out

FROM zig-runtime

COPY --from=zean-build /out/bin/zean /usr/local/bin/zean
COPY --from=zean-source --chown=agent:agent / /opt/zean/

ENV ELAN_HOME=/opt/elan \
    PATH=/opt/elan/bin:${PATH}

RUN install -d -o agent -g agent /opt/elan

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

USER agent

RUN --network=none --mount=from=zig-tools,target=/mnt/zig-tools \
    temp_dir="$(mktemp -d)" \
 && tar -xzf /mnt/zig-tools/elan.tar.gz -C "$temp_dir" elan-init \
 && "$temp_dir/elan-init" -y --no-modify-path --default-toolchain none \
 && rm -rf "$temp_dir" \
 && toolchain="$(cat /opt/zean/lean-toolchain)" \
 && test "$toolchain" = leanprover/lean4:v4.35.0 \
 && lean_dir="$ELAN_HOME/toolchains/leanprover--lean4---v4.35.0" \
 && mkdir -p "$lean_dir" \
 && tar --no-same-owner -xf /mnt/zig-tools/lean.tar.zst -C "$lean_dir" --strip-components=1 \
 && elan default "$toolchain" \
 && lean --version && lake --version && zean --version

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

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    TZ=Asia/Tokyo \
    TLA2TOOLS=/opt/tla2tools/tla2tools.jar
