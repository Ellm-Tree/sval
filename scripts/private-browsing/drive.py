# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Drive a private session in a running Sval, and search a profile for it.

Run by scripts/private-browsing-test.sh (private-windows spec). Standard
library only, like scripts/network-contact/check.py.
"""

import argparse
import http.server
import json
import os
import struct
import sys
import threading
import uuid

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "network-contact"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "lib"))
from check import free_port, share  # noqa: E402
from driven import PROFILE_ROOT, SHARED_ROOT, connect, open_sealed, quit_browser  # noqa: E402

WHO = "private-browsing"

# A private tab's page, served at /<mark>. It writes a record to IndexedDB,
# which Gecko keeps on disk under the profile's storage folder for a private
# window too, and takes the mark as its title once the write is committed,
# which is how the driver knows the page's storage is in use.
PAGE = b"""<!doctype html><meta charset="utf-8"><p id="mark"></p><script>
const mark = location.pathname.slice(1);
document.getElementById("mark").textContent = mark;
const open = indexedDB.open(mark, 1);
open.onupgradeneeded = () => open.result.createObjectStore("marks");
open.onsuccess = () => {
  const tx = open.result.transaction("marks", "readwrite");
  tx.objectStore("marks").put(mark, mark);
  tx.oncomplete = () => { document.title = mark; };
};
</script>
"""


class Site(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if not self.path.startswith("/svalmark"):
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", "text/html")
        self.send_header("Content-Length", str(len(PAGE)))
        self.end_headers()
        self.wfile.write(PAGE)

    def log_message(self, *args):
        pass


DRIVE = r"""
let done = arguments[0];
(async () => {
  const marks = %(marks)s;
  const site = %(site)s;
  const permanent = %(permanent)s;
  const until = async (test, what) => {
    for (let i = 0; i < 300; i++) {
      if (await test()) return;
      await new Promise(r => setTimeout(r, 100));
    }
    throw new Error("timed out waiting for " + what);
  };
  await SvalPanel.started;
  let win = window;
  if (!permanent) {
    // Something for the normal window to sync while the private one is open,
    // marked so the scan can prove it reads inside Sval's sealed files.
    gBrowser.addTrustedTab("about:blank#" + %(normal)s);
    win = OpenBrowserWindow({ private: true });
    await until(() => win.SvalPanel?._started, "the private window");
  }
  await win.SvalPanel.started;
  const panel = win.SvalPanel;
  if (!panel._engine?.isPrivate) throw new Error("the window is not on a private tree");
  const pages = marks.slice(0, 3);
  for (const mark of pages) {
    win.gBrowser.selectedTab = win.gBrowser.addTrustedTab(site + mark);
  }
  await until(async () => {
    const nodes = (await panel._engine.tree()).nodes;
    return Object.values(nodes).filter(n => n.kind === "tab" &&
      marks.some(m => n.content?.url?.includes(m))).length === 3;
  }, "the private tabs to be filed");
  // Each page takes its mark as its title once its IndexedDB write commits.
  await until(() => pages.every(mark =>
    win.gBrowser.tabs.some(tab => tab.linkedBrowser.contentTitle === mark)),
    "the private pages to write to IndexedDB");
  panel._promptForNewGroup = async () => ({ name: marks[3], color: null, emoji: null });
  await panel._addGroup();
  await until(async () => Object.values((await panel._engine.tree()).nodes)
    .some(n => n.content?.name === marks[3]), "the group");
  if (!permanent) await SvalPanel.syncNow();
  // The kill that follows must find the session store's file written with
  // the private window open, as a crash would.
  const { SvalSessionStore } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
  );
  await SvalSessionStore.saveForTests();
  done(JSON.stringify(Object.keys((await panel._engine.tree()).nodes)));
})().catch(e => done("ERR " + e));
"""

RELAUNCHED = r"""
let done = arguments[0];
(async () => {
  await SvalPanel.started;
  if (!SvalPanel.engine?.isPrivate) await SvalPanel.syncNow();
  const { SvalSessionStore } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSessionStore.sys.mjs"
  );
  await SvalSessionStore.saveForTests();
  done("ok");
})().catch(e => done("ERR " + e));
"""


def drive(args):
    marks = [f"svalmark{uuid.uuid4().hex}" for _ in range(4)]
    normal = f"svalnormal{uuid.uuid4().hex}"
    m = connect(args.port, args.profile, WHO)
    if args.shared:
        share(m, args.shared, "private-browsing")
    # Over http from this machine, so each private page is a site with an
    # origin, which a `data:` page is not, and Gecko keeps its storage on disk.
    server = http.server.ThreadingHTTPServer(("127.0.0.1", free_port()), Site)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    try:
        result = m.js(
            DRIVE
            % {
                "marks": json.dumps(marks),
                "site": json.dumps(f"http://127.0.0.1:{server.server_address[1]}/"),
                "normal": json.dumps(normal),
                "permanent": json.dumps(args.permanent),
            },
            120000,
        )
    finally:
        server.shutdown()
    if result.startswith("ERR"):
        sys.exit(f"private-browsing: driving the session failed: {result}")
    ids = json.loads(result)
    with open(args.out, "w") as f:
        json.dump({"private": marks + ids, "normal": normal}, f)
    print(f"private-browsing: drove a private session ({len(ids)} private nodes)", flush=True)
    return 0


def relaunched(args):
    m = connect(args.port, args.profile, WHO)
    result = m.js(RELAUNCHED, 120000)
    if result != "ok":
        sys.exit(f"private-browsing: the relaunch failed: {result}")
    if args.open:
        answer = open_sealed(m, args.open, [PROFILE_ROOT, SHARED_ROOT], WHO)
        for path in answer["unreadable"]:
            print(f"private-browsing: FAIL cannot open the sealed file {path}")
        if answer["unreadable"] or not answer["opened"]:
            sys.exit("private-browsing: the scan cannot see into every file Sval sealed")
        print(f"private-browsing: opened {answer['opened']} sealed file(s)", flush=True)
    quit_browser(m)
    return 0


def lz4_block(src, size):
    """Decompresses one LZ4 block, the format inside Firefox's mozLz4 files."""
    out = bytearray()
    i = 0
    while i < len(src):
        token = src[i]
        i += 1
        literal = token >> 4
        if literal == 15:
            while True:
                b = src[i]
                i += 1
                literal += b
                if b != 255:
                    break
        out += src[i:i + literal]
        i += literal
        if i >= len(src):
            break
        offset = src[i] | (src[i + 1] << 8)
        i += 2
        match = (token & 15) + 4
        if (token & 15) == 15:
            while True:
                b = src[i]
                i += 1
                match += b
                if b != 255:
                    break
        start = len(out) - offset
        for k in range(match):
            out.append(out[start + k])
    return bytes(out[:size])


def texts_of(path):
    with open(path, "rb") as f:
        data = f.read()
    texts = [data, data.replace(b"\0", b"")]
    if data.startswith(b"mozLz40\0"):
        (size,) = struct.unpack("<I", data[8:12])
        try:
            texts.append(lz4_block(data[12:], size))
        except IndexError:
            texts.append(b"")
    return texts


def scan(args):
    with open(args.markers) as f:
        markers = json.load(f)
    marks = [m.encode() for m in markers["private"]]
    normal = markers["normal"].encode()
    seen_normal = False
    found = []
    # Gecko's quota manager keeps every private site's storage here, each
    # site's folder holding a metadata file that names the site
    # (QuotaManager's PERSISTENCE_TYPE_PRIVATE repository). It removes the
    # folder when the last private window closes, at shutdown and at the next
    # start, so a killed browser leaves it until then.
    private_storage = os.path.join(args.profile, "storage", "private") + os.sep
    left = []
    for root in args.roots:
        for dirpath, _, names in os.walk(root):
            for name in names:
                path = os.path.join(dirpath, name)
                if os.path.islink(path) or not os.path.isfile(path):
                    continue
                if path.startswith(private_storage):
                    left.append(path)
                    if args.killed:
                        continue
                opened = args.opened and path.startswith(args.opened + os.sep)
                try:
                    texts = texts_of(path)
                except OSError:
                    # A file another program holds in the temporary folder.
                    continue
                for text in texts:
                    seen_normal = seen_normal or (opened and normal in text)
                    for mark in marks:
                        if mark in text:
                            found.append(f"{path}: {mark.decode()}")
    when = "after the kill" if args.killed else "after the relaunch"
    if args.killed:
        if left:
            print(
                f"private-browsing: KNOWN {len(left)} file(s) of the private sites' "
                f"storage are in {private_storage} until the next start, not searched"
            )
    else:
        found += [f"{path}: a private site's storage" for path in left]
    if args.opened and not seen_normal:
        print(
            "private-browsing: FAIL the normal window's tab is in none of Sval's "
            "opened files, so the scan cannot see into them"
        )
        return 1
    found = sorted(set(found))
    for line in found:
        print(f"private-browsing: FOUND {line}")
    if found:
        print(
            f"private-browsing: FAIL {len(found)} trace(s) of the private session "
            f"on disk {when}"
        )
        return 1
    print(
        f"private-browsing: {when}, none of the private session's marks or node "
        f"ids is in any file under: {', '.join(args.roots)}"
    )
    return 0


def main():
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest="what", required=True)
    d = sub.add_parser("drive")
    d.add_argument("--port", type=int, required=True)
    d.add_argument("--profile", required=True)
    d.add_argument("--out", required=True)
    d.add_argument("--permanent", action="store_true")
    d.add_argument("--shared", help="a shared folder for the normal window to sync to")
    r = sub.add_parser("relaunched")
    r.add_argument("--port", type=int, required=True)
    r.add_argument("--profile", required=True)
    r.add_argument("--open", help="a directory for the plaintext of Sval's sealed files")
    s = sub.add_parser("scan")
    s.add_argument("--markers", required=True)
    s.add_argument(
        "--opened",
        help="the plaintext of Sval's sealed files, which must hold the normal window's tab",
    )
    s.add_argument("--profile", required=True)
    s.add_argument(
        "--killed",
        action="store_true",
        help="the browser was killed and has not started since",
    )
    s.add_argument("roots", nargs="+")
    args = parser.parse_args()
    return {"drive": drive, "relaunched": relaunched, "scan": scan}[args.what](args)


if __name__ == "__main__":
    sys.exit(main())
