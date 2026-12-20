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

# Opens every file Sval sealed under the roots it is given, and writes what
# each one holds into `out`, so a search reads what the files hold. The
# engine opens them (`readable` in engine/src/loro_file.rs), because part of
# a `.loro` file's Loro export is compressed and its bytes do not show every
# string the document holds. Each file is sealed to its path under its root,
# under the profile's key or the sync key. A file that starts with the sealed
# header and opens under neither key is reported, since the search cannot see
# into it.
OPEN = r"""
let done = arguments[0];
(async () => {
  const out = %(out)s;
  await SvalPanel.started;
  const engine = SvalPanel.engine;
  const { SvalIdentity } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalIdentity.sys.mjs"
  );
  const keys = [await SvalIdentity.localKey(), engine.syncKey].filter(Boolean);
  if (keys.length < 2) throw new Error("the window has no sync key");
  const magic = new TextEncoder().encode("svl");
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
      if (bytes.length < 16 || !magic.every((b, i) => bytes[i] === b)) continue;
      // A device file's second copy, its backups, a damaged copy set aside
      // and the copy a move to Loro keeps of its `.json` each hold the
      // file's own bytes, sealed to the file's name (`SECOND_COPY`,
      // `BACKUP`, `SESSION_BACKUP`, `DELETE_BACKUP` and `SET_ASIDE`,
      // `SvalSync.worker.mjs`, and `premigration_path`, engine/src/store.rs).
      const path = file.slice(root.length + 1).replaceAll("\\", "/")
        .replace(/\.bak$|\.(?:backup|session|delete|damaged)-[0-9]+$/, "")
        .replace(/\.premigration$/, ".json");
      let text = null;
      for (const keyBytes of keys) {
        try {
          text = await engine.post("readableText", [{ keyBytes, path, bytes }]);
          break;
        } catch {}
      }
      if (text === null) { unreadable.push(file); continue; }
      await IOUtils.writeUTF8(PathUtils.join(out, `${opened++}.json`), text);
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
