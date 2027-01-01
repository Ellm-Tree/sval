# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Build one of Sval's own programs in tools/ for the tree's target and put it
where the package manifest names it, beside the browser binary:

- sval-mcp, the shim agents launch (patches/package-sval-mcp.patch,
  sval-mcp-ships-with-sval spec §3);
- sval-folder, the helper the browser runs to read and write a shared folder
  (patches/package-sval-folder.patch);
- sval-direct, the helper the browser runs to sync directly with the user's
  other devices (patches/package-sval-direct.patch);
- sval-tailnet, the Go helper that holds Sval's node on the owner's tailnet
  (patches/package-sval-tailnet.patch);
- sval-window, the GTK 4 program that opens Sval's windows on Linux, with the
  library beside it that does the work (patches/package-sval-window.patch).

Each is built with the browser's build id, and the Rust programs with its
version too, so Sval's own installer and updater ship it at the browser's
build.

The programs are built here and never by the Gecko compile, so a change to one
moves no Gecko key. A compiled build names its Rust target and toolchain in
its substs, and a win64 cross-compile links with the lld-link and the LIB path
its configure found. An artifact build compiles no Rust and runs on the
platform it packages for, so it builds for the host.

sval-tailnet is built by the Go toolchain on PATH, for the GOOS and GOARCH
that match the tree's Rust target. Its module states the Go it needs, and Go
fetches that toolchain when the one on PATH is older (GOTOOLCHAIN's default).

sval-window is C, built by the Makefile beside it. It is compiled against the
oldest GTK 4 it runs on, which the build image keeps in /opt/gtk4-sysroot and
SVAL_GTK4_SYSROOT can name, or elsewhere against the system's own.

Run through mach, which provides buildconfig: scripts/stage-sval-mcp.sh,
scripts/stage-sval-folder.sh, scripts/stage-sval-direct.sh,
scripts/stage-sval-tailnet.sh and scripts/stage-sval-window.sh.

    stage-program.py <sval-mcp|sval-folder|sval-direct|sval-tailnet|sval-window>
"""

import os
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path

import buildconfig

REPO_ROOT = Path(__file__).resolve().parent.parent
PROGRAMS = ("sval-mcp", "sval-folder", "sval-direct", "sval-tailnet", "sval-window")

GTK4_SYSROOT = Path(os.environ.get("SVAL_GTK4_SYSROOT", "/opt/gtk4-sysroot"))

# GOOS and GOARCH for each Rust target Sval ships on.
GO_TARGETS = {
    "x86_64-unknown-linux-gnu": ("linux", "amd64"),
    "aarch64-unknown-linux-gnu": ("linux", "arm64"),
    "x86_64-pc-windows-msvc": ("windows", "amd64"),
    "aarch64-pc-windows-msvc": ("windows", "arm64"),
    "x86_64-apple-darwin": ("darwin", "amd64"),
    "aarch64-apple-darwin": ("darwin", "arm64"),
}


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in PROGRAMS:
        sys.exit(f"usage: {sys.argv[0]} <{'|'.join(PROGRAMS)}>")
    name = sys.argv[1]
    substs = buildconfig.substs
    objdir = Path(buildconfig.topobjdir)
    target = substs.get("RUST_TARGET") or ""
    suffix = substs.get("BIN_SUFFIX") or ""

    platform_ini = (objdir / "dist/bin/platform.ini").read_text()
    build_id = next(iter(re.findall(r"^BuildID=(.+)$", platform_ini, re.M)), "")
    if not build_id:
        sys.exit(f"error: {objdir}/dist/bin/platform.ini has no BuildID; build the tree first")

    out = objdir / name
    if name == "sval-window":
        if substs.get("MOZ_WIDGET_TOOLKIT") == "gtk":
            build_window(objdir, build_id, out)
        return
    if name == "sval-tailnet":
        built = build_go(name, target, suffix, build_id, out)
    else:
        built = build_rust(name, target, suffix, build_id, out, substs)
    # macOS packages from the app bundle the build assembled in dist, whose
    # Contents/MacOS is the manifest's @BINPATH@, and mach runs the bundle's
    # xpcshell there too (get_binary_path in python/mozbuild/mozbuild/base.py).
    dest = objdir / "dist/bin"
    if substs.get("OS_ARCH") == "Darwin":
        dest = objdir / "dist" / substs["MOZ_MACBUNDLE_NAME"] / "Contents/MacOS"
    stage(built, dest / f"{name}{suffix}")


def stage(built, staged):
    # A new file swapped in under the name, because macOS kills a signed
    # program rewritten in place (exit 137) while the old one's signature
    # is still cached for that file.
    fresh = staged.with_name(f".{staged.name}.new")
    shutil.copy2(built, fresh)
    os.replace(fresh, staged)
    print(f"==> Staged {staged}")


def build_window(objdir, build_id, out):
    out.mkdir(parents=True, exist_ok=True)
    args = ["make", "-B", f"OUT={out}", f"SVAL_BUILD_ID={build_id}"]
    if GTK4_SYSROOT.is_dir():
        args.append(f"SYSROOT={GTK4_SYSROOT}")
    print(f"==> Building sval-window, build {build_id}", flush=True)
    subprocess.run(args, cwd=REPO_ROOT / "tools/sval-window", check=True)
    for file in ("libsval-window.so", "sval-window"):
        stage(out / file, objdir / "dist/bin" / file)


def build_go(name, target, suffix, build_id, out):
    env = dict(os.environ, CGO_ENABLED="0")
    if target:
        if target not in GO_TARGETS:
            sys.exit(f"error: {name} has no GOOS and GOARCH for {target}")
        env["GOOS"], env["GOARCH"] = GO_TARGETS[target]
    built = out / f"{name}{suffix}"
    # ts_omit_logtail leaves tsnet's log upload out of the binary, so the
    # helper never contacts log.tailscale.com. -buildvcs=false leaves the
    # checkout's git state out of the binary, whose build id names its source.
    out.mkdir(parents=True, exist_ok=True)
    args = [
        "go", "build", "-trimpath", "-buildvcs=false", "-tags", "ts_omit_logtail",
        "-ldflags", f"-X main.build={build_id}", "-o", str(built), ".",
    ]
    print(f"==> Building {name} {target or 'for the host'}, build {build_id}", flush=True)
    subprocess.run(args, env=env, cwd=REPO_ROOT / "tools" / name, check=True)
    return built


def google_drive_secret():
    """The secret Google gave Sval's desktop client, which it asks for with each
    token. Google's OAuth policies bar it from a public repository, so it is
    read from a file outside this one, as mozconfig reads the Safe Browsing key.
    """
    named = os.environ.get("SVAL_GOOGLE_DRIVE_SECRET_FILE")
    path = Path(named) if named else Path.home() / ".config/sval/google-drive-client.secret"
    return path.read_text().strip() if path.is_file() else ""


def build_rust(name, target, suffix, build_id, out, substs):
    args = [substs.get("CARGO") or "cargo", "build", "--release", "--locked"]
    args += ["--manifest-path", str(REPO_ROOT / "tools" / name / "Cargo.toml")]
    release = out / "release"
    if target:
        args += ["--target", target]
        release = out / target / "release"

    env = dict(os.environ, SVAL_BUILD_ID=build_id, CARGO_TARGET_DIR=str(out))
    if substs.get("MOZ_APP_VERSION_DISPLAY"):
        env["SVAL_APP_VERSION"] = substs["MOZ_APP_VERSION_DISPLAY"]
    if substs.get("RUSTC"):
        env["RUSTC"] = substs["RUSTC"]
    if name == "sval-folder":
        secret = google_drive_secret()
        if secret:
            env["SVAL_GOOGLE_DRIVE_SECRET"] = secret
        else:
            print("warning: no Google Drive client secret, so this build can't sign in to Google Drive")
    if target.endswith("-windows-msvc") and platform.system() != "Windows":
        linker = "CARGO_TARGET_" + target.upper().replace("-", "_") + "_LINKER"
        env[linker] = substs.get("LINKER") or ""
        env["LIB"] = substs.get("LIB") or ""

    print(f"==> Building {name} {target or 'for the host'}, build {build_id}", flush=True)
    subprocess.run(args, env=env, check=True)
    return release / f"{name}{suffix}"


if __name__ == "__main__":
    main()
