# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Sval's engine with a window that is a script: it answers the engine as
sval-window does, with no desktop and no GPU, and says what a user's hands
would. Marionette reads what a page made of it."""

import json
import os
import shutil
import socket
import subprocess
import tempfile
import threading
import time
from pathlib import Path

import protocol as p

# How long anything may take on a busy machine. Nothing waits this long when
# it works.
LONG = 60

PREFS = {
    "app.update.disabledForTesting": True,
    "browser.shell.checkDefaultBrowser": False,
    "browser.sval.adblock.updates.enabled": False,
    "browser.sval.firstRun.enabled": False,
    "browser.startup.page": 0,
    "datareporting.policy.dataSubmissionEnabled": False,
    # A page takes clicks and keys as soon as it opens.
    "dom.input_events.security.minNumTicks": 0,
    "dom.input_events.security.minTimeElapsedInMS": 0,
    "network.captive-portal-service.enabled": False,
    "network.connectivity-service.enabled": False,
}


# Runs a function's body as the page's own script, which sees its variables.
RUNNER = """<script>
window.run = (body, args) =>
  JSON.stringify(new Function(body)(...JSON.parse(args)) ?? null);
addEventListener("mousemove", () => (window.pointed = true),
                 { capture: true, once: true });
</script>"""


class Marionette:
    def __init__(self, port):
        deadline = time.monotonic() + LONG
        while True:
            try:
                self.socket = socket.create_connection(("127.0.0.1", port))
                break
            except ConnectionRefusedError:
                if time.monotonic() > deadline:
                    raise
                time.sleep(0.1)
        self.socket.settimeout(LONG)
        self.buffer = b""
        self.last = 0
        self._read()
        self.call("WebDriver:NewSession", {})

    def _read(self):
        while b":" not in self.buffer:
            self.buffer += self._some()
        size, self.buffer = self.buffer.split(b":", 1)
        while len(self.buffer) < int(size):
            self.buffer += self._some()
        body, self.buffer = self.buffer[: int(size)], self.buffer[int(size) :]
        return json.loads(body)

    def _some(self):
        data = self.socket.recv(65536)
        if not data:
            raise EOFError("Sval closed Marionette")
        return data

    def call(self, command, parameters):
        self.last += 1
        body = json.dumps([0, self.last, command, parameters])
        self.socket.sendall(f"{len(body.encode())}:{body}".encode())
        while True:
            answer = self._read()
            if answer[0] == 1 and answer[1] == self.last:
                break
        if answer[2]:
            raise RuntimeError(f"{command}: {answer[2]['message']}")
        return answer[3]

    def run(self, script, *arguments, chrome=False):
        """What `script`, a function's body, returns in the page or, with
        chrome, in Sval's own window."""
        self.call(
            "Marionette:SetContext", {"value": "chrome" if chrome else "content"}
        )
        if not chrome:
            script = (
                "return JSON.parse(window.run("
                f"{json.dumps(script)}, {json.dumps(json.dumps(arguments))}))"
            )
            arguments = ()
        return self.call(
            "WebDriver:ExecuteScript",
            {"script": script, "args": arguments, "sandbox": None},
        )["value"]


class FakeWindow:
    """Sval, running in a window of `size` device pixels at `scale`."""

    def __init__(self, program, size=(1200, 800), scale=1.0, refresh=60):
        self.size, self.scale = size, scale
        self.folder = tempfile.mkdtemp(prefix="sval-window-test-")
        # Omarchy's, whose theme Sval follows.
        self.theme = Path(self.folder, ".local/state/omarchy/current/theme.name")
        self.theme.parent.mkdir(parents=True)
        self.messages = []
        self.changed = threading.Condition()
        self.windows = []
        self.offered = {}
        ours, theirs = socket.socketpair(socket.AF_UNIX, socket.SOCK_SEQPACKET)
        self.wire = p.Wire(ours)
        # As sval-window starts: no buffer layouts, so the engine draws in
        # memory, then the desktop's look and the screen.
        self.look()
        self.wire.send("MSG_SCREEN", width=1920, height=1080, scale=scale,
                       count=refresh)
        self.wire.send("MSG_MODIFIER")
        self.refresh = refresh
        with socket.create_server(("127.0.0.1", 0)) as probe:
            port = probe.getsockname()[1]
        prefs = {**PREFS, "marionette.port": port}
        profile = Path(self.folder, "profile")
        profile.mkdir()
        (profile / "user.js").write_text(
            "".join(
                f"user_pref({json.dumps(k)}, {json.dumps(v)});\n"
                for k, v in prefs.items()
            )
        )
        environment = {
            k: v
            for k, v in os.environ.items()
            if k not in ("WAYLAND_DISPLAY", "DISPLAY")
        }
        environment |= {
            "SVAL_WINDOW_FD": str(theirs.fileno()),
            "MOZ_HEADLESS": "1",
            "MOZ_CRASHREPORTER_DISABLE": "1",
            "HOME": self.folder,
        }
        self.log = open(Path(self.folder, "log"), "w+")
        self.process = subprocess.Popen(
            [program, "--no-remote", "--marionette",
             "--remote-allow-system-access", "--profile", str(profile),
             "about:blank"],
            env=environment, pass_fds=[theirs.fileno()],
            stdout=self.log, stderr=subprocess.STDOUT,
        )
        theirs.close()
        self.reader = threading.Thread(target=self._answer, daemon=True)
        self.reader.start()
        try:
            self.wait_for("MSG_PRESENT")
            self.marionette = Marionette(port)
        except BaseException:
            self.close()
            raise

    def look(self, **changes):
        """Tells the engine the desktop's settings, GNOME's where not given."""
        look = {
            "blink_time": 1200, "blink_timeout": 10, "drag_threshold": 8,
            "double_click": p.CLICK_MAXIMIZE, "middle_click": p.CLICK_NOTHING,
            "antialias": 1, "hinting": 1, "hint_style": 1, "subpixel": 0,
            "font_weight": 400, "accent": -1, **changes,
        }
        self.wire.send("MSG_LOOK", width=-1, height=-1, count=0, x=1.0, y=13.0,
                       text="sans-serif\n", look=look)

    def _answer(self):
        while True:
            try:
                got = self.wire.receive(None)
            except (EOFError, OSError):
                return
            msg, data = got
            kind = p.NAMES.get(msg.type)
            if kind == "MSG_FRAME":
                self.wire.send("MSG_RELEASE", buffer=msg.buffer)
            elif kind == "MSG_WINDOW" and msg.view not in self.windows:
                self.windows.append(msg.view)
                self.wire.send("MSG_SCREEN", view=msg.view, width=1920,
                               height=1080, scale=self.scale,
                               count=self.refresh)
                self.wire.send("MSG_SIZE", view=msg.view, width=self.size[0],
                               height=self.size[1], scale=self.scale)
            elif kind == "MSG_TOKEN":
                self.wire.send("MSG_CLIPBOARD_DATA", b"a-token", count=msg.count)
            elif kind == "MSG_CLIPBOARD_READ":
                found = [t for t in msg.text.decode().split("\n")
                         if t in self.offered]
                self.wire.send("MSG_CLIPBOARD_DATA",
                               self.offered[found[0]] if found else None,
                               count=msg.count)
            elif kind == "MSG_PRESENT":
                self.wire.send("MSG_STATE", view=msg.view, state=p.STATE_ACTIVE)
            with self.changed:
                self.messages.append((kind, msg, data))
                self.changed.notify_all()

    @property
    def view(self):
        return self.windows[0]

    def mark(self):
        """Where the conversation is, for wait_for to look from."""
        with self.changed:
            return len(self.messages)

    def wait_for(self, kind, test=lambda msg: True, since=0, timeout=LONG):
        """The first message of a kind that passes a test, and its data."""
        deadline = time.monotonic() + timeout
        with self.changed:
            at = since
            while True:
                for name, msg, data in self.messages[at:]:
                    if name == kind and test(msg):
                        return msg, data
                at = len(self.messages)
                left = deadline - time.monotonic()
                if left <= 0 or (
                    self.process.poll() is not None and not self.reader.is_alive()
                ):
                    raise AssertionError(f"Sval never sent {kind}\n{self.tail()}")
                self.changed.wait(min(left, 1))

    def offer(self, clipboard, data):
        """Another application fills a clipboard with data by type."""
        self.offered = data
        self.wire.send("MSG_CLIPBOARD_OFFER", "\n".join(data).encode(),
                       code=clipboard)

    def count(self, kind, since):
        with self.changed:
            return sum(name == kind for name, _, _ in self.messages[since:])

    def send(self, kind, data=None, **fields):
        fields.setdefault("view", self.view)
        self.wire.send(kind, data, **fields)

    def tail(self):
        self.log.flush()
        return Path(self.log.name).read_text(errors="replace")[-3000:]

    def open(self, html):
        """Opens a page and waits until it hears the keyboard and the mouse."""
        page = Path(self.folder, f"page{self.mark()}.html")
        page.write_text("<!doctype html><meta charset=utf-8>" + RUNNER + html)
        self.marionette.call("Marionette:SetContext", {"value": "content"})
        self.marionette.call("WebDriver:Navigate", {"url": page.as_uri()})
        self.chrome("gBrowser.selectedBrowser.focus()")
        self.until("return document.hasFocus()", True)
        # The pointer goes to whatever page is on the screen, which can be the
        # one before for as long as the new one's first frame takes. It moves
        # over the page until the page hears it, then leaves the window.
        left, top = self.chrome(
            """const r = gBrowser.selectedBrowser.getBoundingClientRect();
            return [r.left, r.top]""")
        deadline = time.monotonic() + LONG
        step = 0
        while not self.page("return !!window.pointed"):
            if time.monotonic() > deadline:
                raise AssertionError(f"The page never heard the pointer\n{self.tail()}")
            step += 1
            self.send("MSG_MOTION", x=left + 5 + step % 5, y=top + 5)
            time.sleep(0.05)
        self.send("MSG_LEAVE")

    def page(self, script, *arguments):
        return self.marionette.run(script, *arguments)

    def chrome(self, script, *arguments):
        return self.marionette.run(script, *arguments, chrome=True)

    def until(self, script, expected, *arguments, chrome=False):
        """Waits until a script in the page returns what is expected."""
        deadline = time.monotonic() + 10
        while True:
            value = self.marionette.run(script, *arguments, chrome=chrome)
            if value == expected:
                return
            if time.monotonic() > deadline:
                raise AssertionError(f"{script}\n  gave {value!r}\n  not {expected!r}")
            time.sleep(0.05)

    def close(self):
        if self.process.poll() is None:
            self.process.terminate()
            try:
                self.process.wait(LONG)
            except subprocess.TimeoutExpired:
                self.process.kill()
                self.process.wait()
        self.wire.end.close()
        self.log.close()
        shutil.rmtree(self.folder, ignore_errors=True)
