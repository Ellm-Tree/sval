#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Bring Mozilla's webcompat add-on up to the commit webcompat-upstream.txt names.

The add-on holds Mozilla's fixes for sites that break in Firefox, and an ESR
gets no new ones. Sval takes them from mozilla-central as one patch,
patches/backport-webcompat.patch, with a .delete list beside it. Renovate moves
the pin to the newest commit that touches the add-on and then runs this from
the repository's root, which rewrites both files.

Each file is a three-way merge: Mozilla's file at the last pin is the base,
Sval's is one side and Mozilla's at the new pin is the other. A file Sval
leaves alone comes out as Mozilla wrote it, and what Sval removes stays
removed. A conflict stops the run with the file's name, because a merge that
picks a side can drop part of a fix with no sign that it did.

    python3 scripts/sync-webcompat.py            rewrite the patch
    python3 scripts/sync-webcompat.py --check    fail if the pin moved and the patch did not
    python3 scripts/sync-webcompat.py --report OLD NEW
                                                 the site fixes that differ, as JSON
"""

import argparse
import concurrent.futures
import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import time
import urllib.parse
import urllib.request

ADDON = "browser/extensions/webcompat"
FIXES = f"{ADDON}/data/interventions"
NAME = "backport-webcompat"
PIN = pathlib.Path("webcompat-upstream.txt")
PIN_RE = re.compile(r"^WEBCOMPAT_REF=([0-9a-f]{40})$", re.M)
MERGED_RE = re.compile(r"^WEBCOMPAT_MERGED=([0-9a-f]{40})$", re.M)
VERSION_RE = re.compile(r'("version": ")([0-9.]+)(")')
PATCHES = pathlib.Path("patches")
EMBED = "isSmartblockEmbedShim: true"
# The user's git settings stay out, and so does the maintenance git starts in
# the background after a commit, which repacks and deletes objects while the
# next command writes them.
GIT_ENV = {
    "GIT_CONFIG_GLOBAL": os.devnull,
    "GIT_CONFIG_NOSYSTEM": "1",
    "GIT_CONFIG_COUNT": "2",
    "GIT_CONFIG_KEY_0": "maintenance.auto",
    "GIT_CONFIG_VALUE_0": "false",
    "GIT_CONFIG_KEY_1": "gc.auto",
    "GIT_CONFIG_VALUE_1": "0",
}


class Stop(Exception):
    """A state a person has to look at."""


def run(*args, cwd, check=True):
    done = subprocess.run(args, cwd=cwd, env={**os.environ, **GIT_ENV}, capture_output=True)
    if check and done.returncode:
        raise Stop(f"{' '.join(map(str, args[:4]))} failed:\n{done.stderr.decode(errors='replace').strip()}")
    return done


def setting(text, name):
    return re.search(rf"^{name}=(\S+)$", text, re.M).group(1)


class Mozilla:
    """The add-on's files at any commit, from GitHub.

    Git would fetch the directory listing of all of Firefox to reach this one
    folder. GitHub lists the folder in one request, and each file's hash in
    that list proves what is downloaded.
    """

    def __init__(self, remote):
        self.repo = re.fullmatch(r"https://github\.com/(.+?)(?:\.git)?", remote).group(1)
        self.blobs = {}

    @staticmethod
    def get(url):
        for attempt in range(3):
            try:
                with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "sval"}), timeout=30) as response:
                    return response.read()
            except OSError as error:
                if attempt == 2:
                    raise Stop(f"could not read {url}: {error}") from error
                time.sleep(2**attempt)

    def blob(self, commit, path, sha):
        data = self.get(f"https://raw.githubusercontent.com/{self.repo}/{commit}/{urllib.parse.quote(path)}")
        if hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest() != sha:
            raise Stop(f"{path} at {commit} does not match its hash")
        return data

    def files(self, commit):
        """{path: bytes} for the add-on at the commit."""
        spec = urllib.parse.quote(f"{commit}:{ADDON}", safe="")
        tree = json.loads(self.get(f"https://api.github.com/repos/{self.repo}/git/trees/{spec}?recursive=1"))
        if tree.get("truncated"):
            raise Stop("GitHub cut the add-on's file list short")
        listed = {f"{ADDON}/{e['path']}": e["sha"] for e in tree["tree"] if e["type"] == "blob"}
        wanted = {sha: path for path, sha in listed.items() if sha not in self.blobs}
        with concurrent.futures.ThreadPoolExecutor(16) as pool:
            self.blobs.update(zip(wanted, pool.map(lambda item: self.blob(commit, item[1], item[0]), wanted.items())))
        return {path: self.blobs[sha] for path, sha in listed.items()}


def read_tree(root):
    base = root / ADDON
    return {str(p.relative_to(root)): p.read_bytes() for p in sorted(base.rglob("*")) if p.is_file()}


def write_tree(root, files):
    for path, data in files.items():
        target = root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_bytes(data)


def series():
    lines = (PATCHES / "series").read_text(encoding="utf-8").splitlines()
    return [line for line in lines if line.strip() and not line.startswith("#")]


def apply_entries(root, entries):
    """Apply the add-on's part of these series entries to the files in root."""
    for entry in entries:
        path = PATCHES / entry
        text = path.read_text(encoding="utf-8")
        if entry.endswith(".delete"):
            for line in text.splitlines():
                if line.startswith(f"{ADDON}/"):
                    (root / line).unlink()
        elif f"diff --git a/{ADDON}/" in text:
            done = run("git", "apply", f"--include={ADDON}/*", str(path.resolve()), cwd=root, check=False)
            if done.returncode:
                raise Stop(f"{entry} does not apply:\n{done.stderr.decode(errors='replace').strip()}")


def without_version(path, data, version):
    """The manifest with Sval's version in it, so the version never conflicts."""
    if path != f"{ADDON}/manifest.json":
        return data
    return VERSION_RE.sub(rf"\g<1>{version}\g<3>", data.decode(), count=1).encode()


def merge(ours, base, theirs):
    """The add-on with Mozilla's changes from base to theirs made to ours."""
    version = VERSION_RE.search(ours[f"{ADDON}/manifest.json"].decode()).group(2)
    merged, conflicts = dict(ours), []
    with tempfile.TemporaryDirectory() as folder:
        folder = pathlib.Path(folder)
        for path in sorted(set(base) | set(theirs)):
            old, new = (without_version(path, side[path], version) if path in side else None for side in (base, theirs))
            mine = ours.get(path)
            if old == new or mine == new:
                continue
            if old is None and mine is None:
                merged[path] = new
            elif mine is None:
                # Sval removes this file, or never took it.
                continue
            elif mine == old:
                if new is None:
                    del merged[path]
                else:
                    merged[path] = new
            elif old is None or new is None:
                conflicts.append(path)
            else:
                names = []
                for name, data in (("ours", mine), ("base", old), ("theirs", new)):
                    (folder / name).write_bytes(data)
                    names.append(name)
                done = run("git", "merge-file", "-p", *names, cwd=folder, check=False)
                if done.returncode:
                    conflicts.append(path)
                else:
                    merged[path] = done.stdout
    if conflicts:
        raise Stop("Mozilla changed what Sval changes too. Merge these by hand:\n" + "\n".join(f"  {p}" for p in conflicts))
    return merged


def check_whole(files):
    """Stop on a result that could not work: a missing file or a new embed."""
    manifest = json.loads(files[f"{ADDON}/manifest.json"])
    listed = manifest["web_accessible_resources"] + manifest["background"]["scripts"]
    # run.js is generated by the build.
    missing = [p for p in listed if "*" not in p and p != "run.js" and f"{ADDON}/{p}" not in files]
    if missing:
        raise Stop("The manifest lists files that are not there:\n" + "\n".join(f"  {p}" for p in missing))
    if EMBED in files[f"{ADDON}/data/shims.js"].decode():
        raise Stop("Mozilla added a placeholder for a social embed, a feature Sval removes. Leave it out by hand.")


def bump(files, before):
    """Raise the add-on's version, which is what makes a profile read the new set."""
    path = f"{ADDON}/manifest.json"
    first, last = before.rsplit(".", 1)
    files[path] = VERSION_RE.sub(rf"\g<1>{first}.{int(last) + 1}\g<3>", files[path].decode(), count=1).encode()


def write_patch(folder, before, after):
    """The patch and deletion list that turn before into after."""
    root = pathlib.Path(folder)
    run("git", "init", "-q", ".", cwd=root)
    write_tree(root, before)
    run("git", "add", "-A", "-f", ".", cwd=root)
    run("git", "-c", "user.name=sync", "-c", "user.email=sync@localhost", "commit", "-q", "-m", "before", cwd=root)
    for path in before:
        if path not in after:
            (root / path).unlink()
    write_tree(root, after)
    run("git", "add", "-A", "-f", ".", cwd=root)
    diff = run("git", "diff", "--cached", "--no-renames", "--diff-filter=d", "--abbrev=10", "HEAD", cwd=root).stdout
    return diff.decode(), sorted(p for p in before if p not in after)


def check_pin():
    """Renovate commits the moved pin even when this script stopped."""
    text = PIN.read_text(encoding="utf-8")
    new, old = PIN_RE.search(text).group(1), MERGED_RE.search(text).group(1)
    if new != old:
        raise Stop(f"{PIN} names {new[:12]}, and the patch holds {old[:12]}. "
                   "Run scripts/sync-webcompat.py to see what stopped it.")


def sync():
    pin_text = PIN.read_text(encoding="utf-8")
    new, old = PIN_RE.search(pin_text).group(1), MERGED_RE.search(pin_text).group(1)
    esr_text = pathlib.Path("upstream.txt").read_text(encoding="utf-8")
    remote, esr = setting(esr_text, "UPSTREAM_REMOTE"), setting(esr_text, "UPSTREAM_REF")

    entries = series()
    at = entries.index(f"{NAME}.patch")
    end = at + (2 if entries[at + 1 : at + 2] == [f"{NAME}.delete"] else 1)
    patch_path, delete_path = PATCHES / f"{NAME}.patch", PATCHES / f"{NAME}.delete"
    header = patch_path.read_text(encoding="utf-8").split("diff --git ", 1)[0]

    with tempfile.TemporaryDirectory() as work:
        work = pathlib.Path(work)
        for name in ("tree", "diff", "after"):
            (work / name).mkdir()
        mozilla = Mozilla(remote)
        run("git", "init", "-q", ".", cwd=work / "tree")
        write_tree(work / "tree", mozilla.files(esr))
        apply_entries(work / "tree", entries[:at])
        before = read_tree(work / "tree")
        apply_entries(work / "tree", entries[at:end])
        ours = read_tree(work / "tree")

        after = ours
        if new != old:
            after = merge(ours, mozilla.files(old), mozilla.files(new))
            if after != ours:
                bump(after, VERSION_RE.search(ours[f"{ADDON}/manifest.json"].decode()).group(2))
        check_whole(after)

        # The patches after this one have to apply to the result.
        run("git", "init", "-q", ".", cwd=work / "after")
        write_tree(work / "after", after)
        apply_entries(work / "after", entries[end:])

        diff, deleted = write_patch(work / "diff", before, after)

    patch_path.write_text(header + diff, encoding="utf-8")
    delete_path.write_text("".join(f"{p}\n" for p in deleted), encoding="utf-8")
    PIN.write_text(MERGED_RE.sub(f"WEBCOMPAT_MERGED={new}", pin_text), encoding="utf-8")
    print(f"sync-webcompat: {old[:12]} to {new[:12]}, {diff.count('diff --git ')} files changed and {len(deleted)} deleted")


def site_fixes(files):
    return {p: json.loads(d) for p, d in files.items() if p.startswith(f"{FIXES}/") and p.endswith(".json")}


def runs_in_sval(fix):
    """Whether any part of the fix is for a desktop release."""
    for part in fix["interventions"]:
        channels = part.get("only_channels")
        if set(part.get("platforms", [])) - {"android"} and (channels is None or set(channels) & {"stable", "esr"}):
            return True
    return False


def report(old, new):
    """The site fixes that differ between two commits, as JSON."""
    remote = setting(pathlib.Path("upstream.txt").read_text(encoding="utf-8"), "UPSTREAM_REMOTE")
    mozilla = Mozilla(remote)
    before, after = site_fixes(mozilla.files(old)), site_fixes(mozilla.files(new))
    rows = []
    for path in sorted(set(before) | set(after)):
        was, now = before.get(path), after.get(path)
        fix = now or was
        if was == now or not runs_in_sval(fix):
            continue
        rows.append({
            "site": fix["label"],
            "change": "changed" if was and now else "added" if now else "removed",
            "issues": sorted({bug["issue"] for bug in fix["bugs"].values()}),
            "bugs": sorted(fix["bugs"]),
        })
    print(json.dumps(rows, indent=2))


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--report", nargs=2, metavar=("OLD", "NEW"))
    args = parser.parse_args()
    try:
        if args.report:
            report(*args.report)
        elif args.check:
            check_pin()
        else:
            sync()
    except Stop as stop:
        print(f"sync-webcompat: {stop}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
