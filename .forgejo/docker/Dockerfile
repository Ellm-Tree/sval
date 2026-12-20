# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Build environment for Sval's CI jobs.
#
# Nothing in here is a compiler for Gecko. A Gecko build bootstraps its own,
# and `--enable-artifact-builds` implies `--disable-compile-environment`, so an
# artifact build compiles only the front end. That is what makes a Windows
# artifact build possible on a Linux runner with no MSVC and no Windows SDK.
#
# The base is a Node image because Forgejo Actions runs JS actions
# (actions/checkout among them) with the `node` found inside the job container.
# Node plays no part in building Sval; mach installs its own into the mozbuild
# state directory.
#
# CI builds this twice. The Linux suites' image is on Debian 13 and has a
# Wayland desktop, for sval-window needs a newer GTK than Debian 12 has. Everything a release ships is built on Debian 12, whose older C library
# is the oldest Sval runs on.
ARG BASE=node:22-bookworm-slim@sha256:5ec23b7c622b00547753bc6ffd78085dd868a68aeb41c8e0a1418f033e13d96d

# GTK 4 to compile sval-window against (scripts/stage-program.py). It is
# Ubuntu 24.04's, the oldest the window supports, so that what is built runs on
# it and on every later one, and Debian 12's is older still. The headers, the
# libraries to link and the C library's own files are all it keeps.
FROM ubuntu:24.04@sha256:b70dd3c4c01054b2d52f59986b17a9b070612a0a8eee1bc8a8dde885bd120e18 AS gtk4
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      libc6-dev libgtk-4-dev \
    && mkdir -p /sysroot/usr/lib /sysroot/usr/share \
    && cp -a /usr/include /sysroot/usr/ \
    && cp -a /usr/lib/x86_64-linux-gnu /sysroot/usr/lib/ \
    && cp -a /usr/lib64 /sysroot/usr/ \
    && cp -a /usr/share/pkgconfig /sysroot/usr/share/ \
    && ln -s usr/lib /sysroot/lib && ln -s usr/lib64 /sysroot/lib64 \
    && rm -rf /sysroot/usr/lib/x86_64-linux-gnu/dri \
      /sysroot/usr/lib/x86_64-linux-gnu/libLLVM* \
      /sysroot/usr/lib/x86_64-linux-gnu/libgallium*

FROM ${BASE}
ARG DESKTOP=

ENV DEBIAN_FRONTEND=noninteractive \
    MOZBUILD_STATE_PATH=/mozbuild \
    RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# bash, findutils, gzip, make, perl, tar and unzip are the list `mach
# bootstrap` installs on Debian (python/mozboot/mozboot/linux_common.py). The
# rest is what mach itself needs: python3 to run it, zstd and xz for the
# archive formats TaskCluster publishes artifacts in, git for the pinned-commit
# checkout, and wine because configure requires it for any Windows target from
# a non-Windows host (toolkit/moz.configure).
#
# gcc and libc6-dev are for Rust: rustc invokes `cc` to link, the build scripts
# of pure-Rust crates included, so the engine cannot compile without them.
#
# wine64 installs its binaries under /usr/lib/wine; the PATH-visible wrapper
# comes from the wine package, so both are needed.
#
# Everything from libgtk-3-0 onwards is so this image can run a browser, for
# the Linux job's test suites. The list is what Mozilla's own Linux ESR build
# asks for in this base image. Debian's firefox-esr dependencies do not fit:
# Debian system-links libraries Mozilla's binary bundles, and
# Debian's libnss3 shadows the one Firefox ships, which surfaces as
# `NSS_3.101 not found` against libxul. With this list and no libnss3,
# `ldd firefox` reports nothing missing.
#
# libgl1, libegl1, libpci3 and the mesa pair are the software rendering path;
# without them gfx reports `libGL.so.1 missing` and `No GPUs detected via PCI`.
# dbus-x11 provides dbus-launch, without which Gecko cannot create its
# accessibility bus proxy and never maps a window.
#
# mesa-vulkan-drivers and libvulkan1 give WebGPU an adapter: Mesa's software
# Vulkan driver, lavapipe, through the Vulkan loader. wgpu accepts a CPU
# adapter when nothing else is present (wgpu-core's Instance::request_adapter).
#
# Xvfb, as in Mozilla's own test image (it sets DISPLAY and ships
# taskcluster/docker/recipes/xvfb.sh): in this image a browser under Xvfb maps
# its windows and spawns content processes, while `--headless` reports
# `RenderCompositorSWGL failed mapping default framebuffer`.
#
# mutter is the window manager, as in Mozilla's own Linux test tasks, which
# run every suite in a GNOME session (NEED_WINDOW_MANAGER in
# taskcluster/gecko_taskgraph/transforms/job/mozharness_test.py, started by
# taskcluster/scripts/tester/test-linux.sh). On a bare X server nothing
# activates a newly mapped window, so a dialog Gecko opens never becomes
# Services.focus.activeWindow, and toolkit's EnableDelayHelper keeps a
# dialog's Accept button disabled until it does.
#
# pulseaudio and xdg-user-dirs make the container resemble a desktop closely
# enough for tests that assume one. A tab only gains `soundplaying` if audio
# starts, so a test of an audible tab needs a sink; Mozilla's harness starts
# pulseaudio the same way (taskcluster/scripts/tester/test-linux.sh). Gecko's
# BackupService resolves the profile's Documents directory on idle, which
# throws `PathUtils does not support empty paths` when XDG user dirs do not
# exist, an uncaught rejection against whichever test is running.
#
# The upgrade takes fixes from bookworm-security that the pinned base image
# predates. Debian publishes them there first, and the Node image is rebuilt
# on its own schedule.
RUN apt-get update && apt-get upgrade -y --no-install-recommends \
    && apt-get install -y --no-install-recommends \
      bash ca-certificates curl file findutils git gzip make perl procps \
      python3 python3-dev python3-venv python3-pip \
      tar unzip zip xz-utils zstd bzip2 \
      wine wine64 msitools libc6-i386 lib32gcc-s1 \
      gcc libc6-dev pkg-config \
      libgtk-3-0 libdbus-glib-1-2 libasound2 libxt6 libx11-xcb1 libxcb-shm0 \
      libgbm1 libgl1 libegl1 libpci3 libglx-mesa0 libgl1-mesa-dri \
      mesa-vulkan-drivers libvulkan1 \
      xvfb xauth x11-utils dbus-x11 mutter fonts-dejavu-core fontconfig \
      pulseaudio pulseaudio-utils xdg-user-dirs ${DESKTOP} \
    && rm -rf /var/lib/apt/lists/*

COPY --from=gtk4 /sysroot /opt/gtk4-sysroot

# libc6-i386 and lib32gcc-s1 are what the wine configure bootstraps for the
# gecko runner's win64 compile needs to run MIDL, as in Mozilla's own build
# image (taskcluster/docker/debian-build/Dockerfile).
#
# A toolchain the jobs depend on that is absent fails the image build rather
# than a job: wine for the Windows target, msiextract for the gecko
# runner's win64 compile (configure bootstraps the Windows SDK by unpacking its
# .msi files, taskcluster/scripts/misc/get_vs.py), and Xvfb, dbus-launch and
# mutter for running a browser on Linux.
RUN wine --version && command -v msiextract && command -v Xvfb \
    && command -v dbus-launch && command -v xdpyinfo && command -v mutter

# The default toolchain is the one the repository's rust-toolchain.toml pins,
# with every component and target the file lists, so a checkout's builds find
# it installed and rustup has nothing to download at job time. The workflows
# pass the repository root as the `repo` build context, and `rustup toolchain
# install` with no toolchain named installs what the file in its directory
# says. The engine also builds for wasm32-unknown-unknown, which only the image
# needs.
#
# rustup-init is fetched at one version and checked against the SHA-256 its
# release publishes beside it, since the release compile and the Windows
# signing step run in this image.
COPY --from=repo rust-toolchain.toml /tmp/rust-pin/
ARG RUSTUP_VERSION=1.29.3
ARG RUSTUP_SHA256=b1c8cb14e30889e7e2999e6b69e62d9e9b9ffc0f4df8180564d306d9680e6c55
RUN curl --proto '=https' --tlsv1.2 -sSf -o /tmp/rustup-init \
      "https://static.rust-lang.org/rustup/archive/${RUSTUP_VERSION}/x86_64-unknown-linux-gnu/rustup-init" \
    && echo "${RUSTUP_SHA256}  /tmp/rustup-init" | sha256sum -c - \
    && chmod +x /tmp/rustup-init \
    && /tmp/rustup-init -y --no-modify-path --profile minimal --default-toolchain none \
    && rm /tmp/rustup-init \
    && cd /tmp/rust-pin && rustup toolchain install \
    && rustup default "$(rustup show active-toolchain | cut -d' ' -f1)" \
    && cd / && rm -rf /tmp/rust-pin \
    && rustup target add wasm32-unknown-unknown

# sval-tailnet is a Go program, built for every package and tested here.
# scripts/fetch-go.py fetches the Go it pins and checks the archive against
# the SHA-256 go.dev publishes, as rustup-init is checked above.
COPY --from=repo scripts/fetch-go.py /tmp/fetch-go.py
RUN python3 -I /tmp/fetch-go.py /usr/local linux-amd64 && rm /tmp/fetch-go.py \
    && /usr/local/go/bin/go version
ENV PATH=/usr/local/go/bin:$PATH

# Must match the engine's wasm-bindgen dependency exactly; a mismatched CLI
# generates glue the module rejects at instantiation.
RUN cargo install wasm-bindgen-cli --version 0.2.130 --locked

# Last, so it covers everything the installs above wrote, the registry
# included: the test user runs cargo too, when mach lint builds mozcheck.
RUN chmod -R a+rwX "$RUSTUP_HOME" "$CARGO_HOME"

# Mount point for the cached mozbuild state directory (mach reads
# MOZBUILD_STATE_PATH). A named Docker volume there keeps what mach downloads
# between runs, without putting build state on the runner VM's filesystem.
RUN mkdir -p /mozbuild
