# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Launch Sval with its shared folder dropped, and judge what the launch drew.

Run by scripts/dropped-share-test.sh, whose header says what is checked and
why. Standard library only, like scripts/network-contact/check.py.
"""

import argparse
import http.server
import json
import os
import signal
import subprocess
import sys
import threading
import urllib.request
import uuid

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "network-contact"))
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "lib"))
from check import free_port, share  # noqa: E402
from driven import SHARED_ROOT, connect, open_sealed, quit_browser  # noqa: E402

WHO = "dropped-share"
REPO_ROOT = os.path.join(os.path.dirname(__file__), "..", "..")

# The longest a fault switch keeps a fault before lifting it by itself. Each
# launch renews the fault for this long, and the run checks that the fault
# was still in force when the launch had been judged.
FAULT_TTL_S = 300

# How long a Linux mount takes to answer again after the switch restores it,
# as `SvalSharesTestUtils.reconnectMs` has it for the share suites.
RECONNECT_MS = 20000

# A shared step that meets a dropped share ends at SHARED_STEP_TIMEOUT_MS at
# the latest, and the helper's own start can take a few seconds on a loaded
# runner: the share suites' UNREACHABLE_WITHIN_MS.
HELPER_START_MS = 15000

# What a pass needs besides its shared steps, as the share suites'
# PASS_MARGIN_MS.
PASS_MARGIN_MS = 5000

# What Marionette needs to carry a script's answer back, past the script's
# own waits.
ANSWER_MARGIN_MS = 30000

# How long past Gecko's own limit for a quit a browser may take to be gone.
QUIT_MARGIN_S = 30


class Site(http.server.BaseHTTPRequestHandler):
    """The pages the run's tabs show, each at /<mark>.

    Over http from this machine: an address Sval may sync
    (`syncableAddress`), so the tab reaches the shared folder, and a page off
    `about:`, so the Workspace holding the tab is one the user touched
    (`isUntouchedWorkspace`) and a closing window keeps it.
    """

    def do_GET(self):
        body = self.path[1:].encode()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


HELPERS = r"""
  const until = async (test, what, ms) => {
    const deadline = Date.now() + ms;
    while (!(await test())) {
      if (Date.now() > deadline) throw new Error("timed out waiting for " + what);
      await new Promise(r => setTimeout(r, 100));
    }
  };
  const filed = async mark => {
    const nodes = (await SvalPanel.engine.tree()).nodes;
    return Object.keys(nodes).find(
      id => nodes[id].kind === "tab" && nodes[id].content?.url?.includes(mark)
    );
  };
  const page = mark => %(site)s + mark;
  const { SHARED_STEP_TIMEOUT_MS } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalSharedFolder.sys.mjs"
  );
"""

# The state a launch must draw: two tabs opened in the window's own
# Workspace as a person opens them, and a second Workspace holding a tab,
# all of it published to the shared folder before the quit.
SEED = r"""
let done = arguments[0];
(async () => {
  const marks = %(marks)s;
  %(helpers)s
  await SvalPanel.started;
  const { engine } = SvalPanel;
  for (const mark of marks.slice(0, 2)) {
    gBrowser.addTrustedTab(page(mark));
    await until(() => filed(mark), "the tab to be filed", 30000);
  }
  const ws = await engine.mutate({
    kind: "addWorkspace", name: marks[2], id: crypto.randomUUID(), now: Date.now(),
  });
  const tab = await engine.mutate({
    kind: "addTab", parent: ws, name: "A page", url: page(marks[3]),
    id: crypto.randomUUID(), now: Date.now(),
  });
  const answer = await SvalPanel.syncWithFolder();
  if (answer !== "reached") throw new Error("the shared folder answered " + answer);
  done(JSON.stringify({
    stepMs: SHARED_STEP_TIMEOUT_MS,
    made: {
      workspaces: [SvalPanel._workspace.id, ws],
      tabs: [await filed(marks[0]), await filed(marks[1]), tab],
    },
  }));
})().catch(e => done("ERR " + e));
"""

# What a launch drew and when, read once the panel has started, and then
# what the shared folder's first step answered. `sval-panel-ready` is the
# User Timing mark the panel sets when its launch has drawn the Workspace and
# restored its tabs, and `unreachableSince` is when the profile first heard
# of a shared step that did not reach the folder. Both are the browser's own
# records, so the answer does not depend on when this script connected.
LAUNCHED = r"""
let done = arguments[0];
(async () => {
  const expected = %(expected)s;
  %(helpers)s
  await SvalPanel.started;
  const { workspaceIds } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTree.sys.mjs"
  );
  const all = [...expected.workspaces, ...expected.tabs];
  const [ready] = performance.getEntriesByName("sval-panel-ready");
  const nodes = SvalPanel.nodes;
  const shown = SvalPanel._workspace.id;
  const rows = new Set(
    [...document.querySelectorAll(".sval-row[data-node-id]")].map(r => r.dataset.nodeId)
  );
  const inShown = id => {
    for (let n = nodes[id]; n; n = nodes[n.placement?.parent]) {
      if (n.placement?.parent === shown) return true;
    }
    return false;
  };
  const drawn = {
    readyMs: ready?.startTime ?? null,
    readyAt: ready ? performance.timeOrigin + ready.startTime : null,
    stepMs: SHARED_STEP_TIMEOUT_MS,
    notHeld: all.filter(id => !(id in nodes)),
    notListed: expected.workspaces.filter(id => !workspaceIds(nodes).includes(id)),
    notDrawn: expected.tabs.filter(id => inShown(id) && !rows.has(id)),
    rows: expected.tabs.filter(id => inShown(id) && rows.has(id)).length,
    retrying: SvalPanel._startRetryTimer !== null,
  };
  const state = SvalPanel.syncState;
  let answered = true;
  try {
    await until(
      () => state.folderState !== "none",
      "the shared folder's first answer",
      SHARED_STEP_TIMEOUT_MS + %(helper_start_ms)s
    );
  } catch {
    answered = false;
  }
  done(JSON.stringify({
    ...drawn,
    answered,
    folderState: state.folderState,
    folderProblem: state.folderProblem,
    unreachableSince: state.unreachableSince,
    lost: all.filter(id => !(id in SvalPanel.nodes)),
  }));
})().catch(e => done("ERR " + e));
"""

# An edit made while the folder is away: a Workspace, and a tab opened in the
# window. Nothing here saves it: the quit that follows is what must.
EDIT = r"""
let done = arguments[0];
(async () => {
  const marks = %(marks)s;
  %(helpers)s
  if (SvalPanel.syncState.folderState !== "unreachable") {
    throw new Error("the shared folder is " + SvalPanel.syncState.folderState);
  }
  const ws = await SvalPanel.engine.mutate({
    kind: "addWorkspace", name: marks[0], id: crypto.randomUUID(), now: Date.now(),
  });
  gBrowser.addTrustedTab(page(marks[1]));
  await until(() => filed(marks[1]), "the tab to be filed", 30000);
  done(JSON.stringify({ workspaces: [ws], tabs: [await filed(marks[1])] }));
})().catch(e => done("ERR " + e));
"""

# Asks the shared folder until it answers, which a restored share does once
# its mount reconnects and any helper stuck on it has gone.
REACHED = r"""
let done = arguments[0];
(async () => {
  const deadline = Date.now() + %(within_ms)s;
  let answer = await SvalPanel.syncWithFolder();
  while (answer !== "reached" && Date.now() < deadline) {
    await new Promise(r => setTimeout(r, 1000));
    answer = await SvalPanel.syncWithFolder();
  }
  done(JSON.stringify({ answer, problem: SvalPanel.syncState.folderProblem }));
})().catch(e => done("ERR " + e));
"""

CRASH_TIMEOUT = 'arguments[0](Services.prefs.getIntPref("toolkit.asyncshutdown.crash_timeout"))'


class Failed(Exception):
    """A step that did not happen, so nothing after it can be judged."""


def say(name, text):
    print(f"{WHO}: {name}: {text}", flush=True)


def fail(name, text):
    print(f"{WHO}: FAIL {name}: {text}", flush=True)


def js(m, source, timeout_ms=60000):
    result = m.js(source, timeout_ms)
    if result.startswith("ERR"):
        raise Failed(result[4:])
    return json.loads(result)


class Switch:
    """The runner's fault switch, for one share."""

    def __init__(self, control, name):
        self.control = control
        self.name = name
        # The switch is at an address of the runner's own network.
        self.opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))

    def _call(self, method, path):
        request = urllib.request.Request(f"{self.control}/{path}", method=method)
        with self.opener.open(request, timeout=10) as answer:
            return json.load(answer)

    def drop(self):
        self._call("POST", f"drop?share={self.name}&ttl={FAULT_TTL_S}")

    def restore(self):
        self._call("POST", f"restore?share={self.name}")

    def dropped(self):
        return self._call("GET", "state").get(self.name) == "drop"


class MovedAway:
    """The stand-in for a developer's machine, which has no fault switch.

    A drop moves the shared folder aside, so its path is missing, and a
    restore moves it back. A missing folder is unreachable (local-copy spec
    §4.3), and the helper says so at once. That proves the launch and the
    edit with a folder that is away. It proves nothing about a network mount
    that refuses or hangs, where the helper runs into its limit.
    """

    def __init__(self, folder):
        self.folder = folder
        self.aside = folder + ".away"

    def drop(self):
        if not os.path.isdir(self.aside):
            os.rename(self.folder, self.aside)

    def restore(self):
        if os.path.isdir(self.aside):
            os.rename(self.aside, self.folder)

    def dropped(self):
        return os.path.isdir(self.aside) and not os.path.exists(self.folder)


class Browser:
    """Sval on the run's profile, started and stopped by this script."""

    def __init__(self, profile, port, log):
        self.profile = profile
        self.port = port
        self.log = log
        self.proc = None

    def start(self):
        # A session of its own, so that stopping a browser that will not quit
        # stops its processes and no others. The launcher ends when the
        # browser does.
        with open(self.log, "ab") as log:
            self.proc = subprocess.Popen(
                [
                    os.path.join(REPO_ROOT, "scripts", "run.sh"),
                    "--headless",
                    "--marionette",
                    "--remote-allow-system-access",
                ],
                env={**os.environ, "SVAL_DEV_PROFILE": self.profile},
                stdout=log,
                stderr=subprocess.STDOUT,
                start_new_session=True,
            )
        return connect(self.port, self.profile, WHO)

    def quit(self, m):
        # AsyncShutdown ends a quit stuck in one phase after this pref's time
        # (`PREF_DELAY_CRASH_MS`, AsyncShutdown.sys.mjs).
        limit_s = m.js(CRASH_TIMEOUT) / 1000 + QUIT_MARGIN_S
        quit_browser(m)
        try:
            status = self.proc.wait(timeout=limit_s)
        except subprocess.TimeoutExpired:
            raise Failed(f"Sval was still running {limit_s:g} s after it was asked to quit")
        if status:
            raise Failed(f"Sval's quit ended with status {status}")

    def stop(self):
        if self.proc and self.proc.poll() is None:
            os.killpg(self.proc.pid, signal.SIGKILL)
            self.proc.wait()


def launched(m, expected, step_ms, helpers):
    """What the launch `m` reaches drew, and what its shared folder answered."""
    source = LAUNCHED % {
        "expected": json.dumps(expected),
        "helper_start_ms": HELPER_START_MS,
        "helpers": helpers,
    }
    return js(m, source, step_ms + HELPER_START_MS + ANSWER_MARGIN_MS)


def judge(name, when, drawn, fault):
    """Prints what is wrong with a launch made while the share was dropped.

    Answers whether nothing is.
    """
    bad = []
    if drawn["readyAt"] is None:
        bad.append("the panel never finished drawing")
    for key, what in (
        ("notHeld", "the panel is missing"),
        ("notListed", "the panel lists no Workspace for"),
        ("notDrawn", "the panel drew no row for the tab"),
        ("lost", "the panel lost, once the folder had answered,"),
    ):
        if drawn[key]:
            bad.append(f"{what} {', '.join(drawn[key])}")
    if drawn["retrying"]:
        bad.append("the launch is waiting to try again")
    # The premise: the share was dropped for the whole launch. Without it the
    # launch could have read the folder, and the run proved nothing.
    if not drawn["answered"]:
        bad.append("no shared step ended, so the run cannot tell when the folder was asked")
    elif drawn["folderState"] != "unreachable" or drawn["unreachableSince"] is None:
        bad.append(f"the shared folder answered \"{drawn['folderState']}\": the drop did not take effect")
    elif not fault.dropped():
        bad.append("the fault lifted before the launch had been judged")
    elif drawn["readyAt"] is not None:
        before = drawn["unreachableSince"] - drawn["readyAt"]
        if before <= 0:
            bad.append(
                f"the panel finished drawing {-before:.0f} ms after the shared "
                "folder's first step had ended: the launch waited on the share"
            )
        if drawn["readyMs"] >= drawn["stepMs"]:
            bad.append(
                f"the panel took {drawn['readyMs']:.0f} ms to draw, and a shared "
                f"step's limit is {drawn['stepMs']} ms: the launch waited on the share"
            )
    for line in bad:
        fail(name, f"{when}: {line}")
    if not bad:
        say(
            name,
            f"{when}: the panel drew every Workspace and tab ({drawn['rows']} "
            f"rows) {drawn['readyMs']:.0f} ms into the window, "
            f"{drawn['unreachableSince'] - drawn['readyAt']:.0f} ms before the "
            f"dropped folder's first step ended (\"{drawn['folderProblem']}\")",
        )
    return not bad


def reached_folder(m, name, marks, opened):
    """Whether the folder's files hold the edit, and says so when they do not."""
    answer = open_sealed(m, opened, [SHARED_ROOT], WHO)
    for path in answer["unreadable"]:
        fail(name, f"cannot open the sealed file {path}")
    texts = []
    for entry in sorted(os.listdir(opened)):
        with open(os.path.join(opened, entry), "rb") as f:
            texts.append(f.read())

    def holds(mark):
        return any(mark.encode() in text for text in texts)

    # A tab published before the drop must turn up, or the search could not
    # see into the folder's files.
    if not holds(marks[0]):
        fail(
            name,
            "a tab published before the drop is in none of the folder's "
            f"{answer['opened']} opened file(s), so the search cannot see into them",
        )
        return False
    missing = [
        what for what, mark in (("Workspace", marks[4]), ("tab", marks[5])) if not holds(mark)
    ]
    if missing:
        fail(
            name,
            f"the {' and the '.join(missing)} made with the share dropped did "
            "not reach the restored folder",
        )
    return not missing and not answer["unreadable"]


def run(args):
    name = args.share
    marks = [f"svaldropped{uuid.uuid4().hex}" for _ in range(6)]
    if args.local:
        folder = args.folder
        os.makedirs(folder)
        fault = MovedAway(folder)
    else:
        folder = os.path.join(args.folder, f"dropped-share-{uuid.uuid4().hex[:6]}")
        fault = Switch(args.control, name)
    browser = Browser(args.profile, args.port, args.log)
    server = http.server.ThreadingHTTPServer(("127.0.0.1", free_port()), Site)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    helpers = HELPERS % {"site": json.dumps(f"http://127.0.0.1:{server.server_address[1]}/")}
    ok = True
    try:
        if not args.local:
            fault.restore()
            # A share that does not answer blocks a call on it for good, so
            # the one call this script makes on the share has a limit.
            subprocess.run(["mkdir", "-p", folder], check=True, timeout=20)
        say(name, "launch, share a folder and make two Workspaces")
        m = browser.start()
        share(m, folder, WHO)
        seed = js(m, SEED % {"marks": json.dumps(marks[:4]), "helpers": helpers})
        made, step_ms = seed["made"], seed["stepMs"]
        browser.quit(m)

        say(name, "drop the share and launch")
        fault.drop()
        m = browser.start()
        ok &= judge(name, "the launch with the share dropped", launched(m, made, step_ms, helpers), fault)

        say(name, "make a Workspace and open a tab, then quit")
        edit = js(m, EDIT % {"marks": json.dumps(marks[4:]), "helpers": helpers})
        browser.quit(m)

        say(name, "launch again with the share still dropped")
        fault.drop()
        m = browser.start()
        made = {key: made[key] + edit[key] for key in made}
        drawn = launched(m, made, step_ms, helpers)
        ok &= judge(name, "the launch after the edit", drawn, fault)
        if set(drawn["notHeld"]) & set(edit["workspaces"] + edit["tabs"]):
            fail(name, "the edit made with the share dropped did not survive the quit")
        else:
            say(name, "the edit made with the share dropped survived the quit")

        say(name, "restore the share")
        fault.restore()
        # The last ask starts before the limit and waits out at most two
        # steps (`askLimitMs` in the share suites).
        within_ms = RECONNECT_MS + step_ms + HELPER_START_MS
        ask_ms = 2 * step_ms + PASS_MARGIN_MS
        reached = js(m, REACHED % {"within_ms": within_ms}, within_ms + ask_ms + ANSWER_MARGIN_MS)
        if reached["answer"] != "reached":
            fail(
                name,
                f"the restored share answered \"{reached['answer']}\" "
                f"({reached['problem']}) for {within_ms} ms",
            )
            ok = False
        elif reached_folder(m, name, marks, args.opened):
            say(name, "the edit reached the restored folder")
        else:
            ok = False
        browser.quit(m)
    except (Failed, OSError, RuntimeError, subprocess.SubprocessError) as err:
        # A step that did not happen: a script Sval refused, a switch that
        # did not answer, a share that took no directory.
        fail(name, str(err))
        ok = False
    finally:
        browser.stop()
        server.shutdown()
        try:
            fault.restore()
        except OSError as err:
            say(name, f"could not restore the share: {err}")
    return 0 if ok else 1


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--share", required=True, help="the share's name: nfs, smb or local")
    parser.add_argument("--folder", required=True, help="the share's run directory")
    parser.add_argument("--control", help="the fault switch's address")
    parser.add_argument(
        "--local",
        action="store_true",
        help="no fault switch: --folder is the shared folder, and a drop moves it aside",
    )
    parser.add_argument("--profile", required=True)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--log", required=True, help="a file for the browser's output")
    parser.add_argument("--opened", required=True, help="a directory for the folder's plaintext")
    args = parser.parse_args()
    if not args.local and not args.control:
        parser.error("--control or --local")
    # Ends through `finally`, so the browser stops and the share is restored.
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(f"{WHO}: terminated"))
    return run(args)


if __name__ == "__main__":
    sys.exit(main())
