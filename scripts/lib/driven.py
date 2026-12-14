# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Pieces the scripts that drive a launched Sval through Marionette share.

Standard library only, like scripts/network-contact/check.py, whose
Marionette client this uses.
"""

import json
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "network-contact"))
from check import Marionette  # noqa: E402

# Opens every file Sval sealed under the roots it is given, and writes each
# one's plaintext into `out`, so a search reads what the files hold. It
# mirrors `seal` in engine/src/crypto.rs: AES-256-GCM under the key
# HKDF-SHA256 expands from the root key with "sval seal v1" and no salt, the
# file being the header, a 12-byte nonce, then the ciphertext and tag, and
# the associated data the header then the file's path under its root. A file
# that starts with the header and opens under neither key is reported, since
# the search cannot see into it.
OPEN = r"""
let done = arguments[0];
(async () => {
  const out = %(out)s;
  await SvalPanel.started;
  const engine = SvalPanel.engine;
  const { SvalIdentity } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIdentity.sys.mjs"
  );
  const raw = [await SvalIdentity.localKey(), engine.syncKey].filter(Boolean);
  if (raw.length < 2) throw new Error("the window has no sync key");
  const keys = await Promise.all(raw.map(async bytes => {
    const base = await crypto.subtle.importKey("raw", bytes, "HKDF", false, ["deriveKey"]);
    return crypto.subtle.deriveKey(
      { name: "HKDF", hash: "SHA-256", salt: new Uint8Array(),
        info: new TextEncoder().encode("sval seal v1") },
      base, { name: "AES-GCM", length: 256 }, false, ["decrypt"]);
  }));
  const header = new Uint8Array([0x73, 0x76, 0x6c, 1]);
  // The profile's `lock` is a symlink to nothing on Linux, which stat
  // cannot follow, and holds nothing Sval wrote.
  const files = async function* (dir) {
    for (const child of await IOUtils.getChildren(dir)) {
      const type = await IOUtils.stat(child).then(s => s.type, () => null);
      if (type === "directory") yield* files(child);
      else if (type === "regular") yield child;
    }
  };
  let opened = 0;
  const unreadable = [];
  for (const root of [%(roots)s]) {
    for await (const file of files(root)) {
      const bytes = await IOUtils.read(file);
      if (bytes.length < 16 || !header.every((b, i) => bytes[i] === b)) continue;
      // A device file's second copy, its backups and a damaged copy set
      // aside each hold the file's own bytes, sealed to the file's name
      // (`SECOND_COPY`, `BACKUP`, `SESSION_BACKUP`, `DELETE_BACKUP` and
      // `SET_ASIDE`, `SvalSync.worker.mjs`).
      const path = file.slice(root.length + 1).replaceAll("\\", "/")
        .replace(/\.bak$|\.(?:backup|session|delete|damaged)-[0-9]+$/, "");
      const aad = new Uint8Array([...header, ...new TextEncoder().encode(path)]);
      let plain = null;
      for (const key of keys) {
        try {
          plain = await crypto.subtle.decrypt(
            { name: "AES-GCM", iv: bytes.subarray(4, 16), additionalData: aad },
            key, bytes.subarray(16));
          break;
        } catch {}
      }
      if (!plain) { unreadable.push(file); continue; }
      await IOUtils.write(PathUtils.join(out, `${opened++}.json`), new Uint8Array(plain));
    }
  }
  done(JSON.stringify({ opened, unreadable }));
})().catch(e => done("ERR " + e));
"""

# The engine's two locations, as `OPEN` names them.
PROFILE_ROOT = "engine.root"
SHARED_ROOT = "engine.sharedRoot"


def connect(port, profile, who):
    """A Marionette session with the browser running on `profile`."""
    m = Marionette(port)
    actual = m.js("arguments[0](PathUtils.profileDir)")
    if os.path.realpath(actual) != os.path.realpath(profile):
        sys.exit(f"{who}: Marionette answered for {actual}, not {profile}")
    return m


def open_sealed(m, out, roots, who):
    """Writes the plaintext of the files Sval sealed under `roots` into `out`.

    Answers `{"opened": count, "unreadable": [paths]}`.
    """
    os.makedirs(out, exist_ok=True)
    result = m.js(OPEN % {"out": json.dumps(out), "roots": ", ".join(roots)}, 120000)
    if result.startswith("ERR"):
        sys.exit(f"{who}: opening Sval's files failed: {result}")
    return json.loads(result)


def quit_browser(m):
    """Asks the browser to quit, as File > Quit does."""
    try:
        m.cmd("Marionette:Quit", {"flags": ["eAttemptQuit"]})
    except (OSError, ConnectionError, RuntimeError):
        pass
