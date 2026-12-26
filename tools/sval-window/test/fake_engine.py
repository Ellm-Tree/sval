# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""sval-window itself, on a desktop made for the test, with an engine that is a
script. The desktop is sway with no screen: it takes keys from wtype, the
pointer from mouse.py and gives its picture to grim."""

import json
import os
import shutil
import socket
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import protocol as p
from mouse import Mouse

LONG = 15
HERE = Path(__file__).resolve().parent

SWAY = """
output HEADLESS-1 mode --custom 1280x800@{rate}Hz scale {scale}
default_border none
xwayland disable
focus_follows_mouse no
focus_on_window_activation focus
seat * pointer_constraint enable
for_window [app_id=".*"] floating enable
"""


class Desktop:
    def __init__(self, scale=1, rate=60):
        self.scale = scale
        self.folder = tempfile.mkdtemp(prefix="sval-desktop-")
        config = Path(self.folder, "config")
        config.write_text(SWAY.format(scale=scale, rate=rate))
        self.environment = {
            **{k: v for k, v in os.environ.items()
               if k not in ("DISPLAY", "WAYLAND_DISPLAY", "SWAYSOCK")},
            "XDG_RUNTIME_DIR": self.folder,
            "WLR_BACKENDS": "headless",
            "WLR_LIBINPUT_NO_DEVICES": "1",
            "WLR_RENDERER": "pixman",
            "LIBGL_ALWAYS_SOFTWARE": "1",
            "GTK_A11Y": "none",
            "GTK_IM_MODULE": "gtk-im-context-simple",
        }
        self.log = open(Path(self.folder, "log"), "w+")
        self.sway = subprocess.Popen(
            ["sway", "-c", str(config)], env=self.environment, stdout=self.log,
            stderr=subprocess.STDOUT,
        )
        deadline = time.monotonic() + LONG
        while not self.environment.get("SWAYSOCK"):
            found = list(Path(self.folder).glob("sway-ipc.*.sock"))
            shown = [f for f in Path(self.folder).glob("wayland-*") if f.is_socket()]
            if found and shown:
                self.environment["SWAYSOCK"] = str(found[0])
                self.environment["WAYLAND_DISPLAY"] = shown[0].name
            elif time.monotonic() > deadline or self.sway.poll() is not None:
                raise AssertionError("sway never started\n" + self.tail())
            time.sleep(0.05)
        # A seat has a keyboard for as long as this holds one.
        self.keyboard = subprocess.Popen(
            ["wtype", "-s", "4000000"], env=self.environment
        )
        self.mouse = Mouse(
            os.path.join(self.folder, self.environment["WAYLAND_DISPLAY"]),
            1280, 800,
        )

    def tail(self):
        self.log.flush()
        return Path(self.log.name).read_text(errors="replace")[-3000:]

    def run(self, *command, data=None, check=True):
        return subprocess.run(
            command, env=self.environment, input=data, stdout=subprocess.PIPE,
            check=check, timeout=LONG,
        ).stdout

    def ask(self, what):
        return json.loads(self.run("swaymsg", "-r", "-t", what))

    def tell(self, *words):
        self.run("swaymsg", *words)

    def windows(self):
        def walk(node):
            if node.get("app_id"):
                yield node
            for child in node["nodes"] + node["floating_nodes"]:
                yield from walk(child)

        return list(walk(self.ask("get_tree")))

    def picture(self):
        """The screen, as rows of RGB in device pixels."""
        head, size, _, pixels = self.run("grim", "-t", "ppm", "-").split(b"\n", 3)
        assert head == b"P6"
        width, height = map(int, size.split())
        return [pixels[y * width * 3 : (y + 1) * width * 3] for y in range(height)]

    def box(self, color):
        """The left, top, right and bottom of what has a color, or None."""
        found = None
        for y, row in enumerate(self.picture()):
            at = row.find(color)
            while at >= 0 and at % 3:
                at = row.find(color, at + 1)
            if at < 0:
                continue
            last = row.rfind(color)
            while last % 3:
                last = row.rfind(color, 0, last + 2)
            left, right = at // 3, last // 3 + 1
            found = (
                (left, y, right, y + 1)
                if not found
                else (min(found[0], left), found[1], max(found[2], right), y + 1)
            )
        return found

    def close(self):
        self.mouse.close()
        self.keyboard.kill()
        self.keyboard.wait()
        self.sway.terminate()
        self.sway.wait(LONG)
        self.log.close()
        shutil.rmtree(self.folder, ignore_errors=True)


class FakeEngine:
    def __init__(self, desktop, program):
        self.desktop = desktop
        self.buffers = 0
        self.asked = 1000
        # The last message of each kind about each view.
        self.latest = {}
        path = os.path.join(tempfile.mkdtemp(dir=desktop.folder), "engine")
        with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as door:
            door.bind(path)
            door.listen()
            door.settimeout(LONG)
            self.process = subprocess.Popen(
                [program, sys.executable, str(HERE / "relay.py"), path],
                env=desktop.environment, stdout=desktop.log,
                stderr=subprocess.STDOUT,
            )
            try:
                inside, _ = door.accept()
            except TimeoutError:
                raise AssertionError("sval-window never started\n" + desktop.tail())
            with inside:
                _, fds, _, _ = socket.recv_fds(inside, 16, 1)
        self.wire = p.Wire(socket.socket(fileno=fds[0]))

    def send(self, kind, data=None, **fields):
        self.wire.send(kind, data, **fields)

    def wait_for(self, kind, test=lambda msg: True, timeout=LONG):
        """The next message of a kind that passes a test, and its data. What
        comes before it is passed over."""
        deadline = time.monotonic() + timeout
        passed = []
        while True:
            left = deadline - time.monotonic()
            got = self.wire.receive(left) if left > 0 else None
            if not got:
                raise AssertionError(
                    f"sval-window never sent {kind}, but {passed[-20:]}\n"
                    + self.desktop.tail()
                )
            name = self._note(got[0])
            if name == kind and test(got[0]):
                return got
            passed.append(name)

    def _note(self, msg):
        name = p.NAMES.get(msg.type)
        self.latest[name, msg.view] = msg
        return name

    def drain(self, quiet=0.3):
        """Every message until none comes for a moment."""
        found = []
        while got := self.wire.receive(quiet):
            self._note(got[0])
            found.append(got[0])
        return found

    def settle(self):
        """Waits until the window has taken in what was sent before."""
        self.asked += 1
        self.send("MSG_CLIPBOARD_READ", count=self.asked, text="none/none")
        self.wait_for("MSG_CLIPBOARD_DATA", lambda m: m.count == self.asked)

    def paint(self, view, width, height, color, room=0):
        """Shows a picture of one color, inside see-through room."""
        self.buffers += 1
        b, g, r = color[2], color[1], color[0]
        clear, solid = b"\0\0\0\0", bytes((b, g, r, 255))
        blank = clear * width
        line = clear * room + solid * (width - 2 * room) + clear * room
        pixels = blank * room + line * (height - 2 * room) + blank * room
        self.send("MSG_FRAME", pixels, view=view, buffer=self.buffers,
                  width=width, height=height, buffer_width=width,
                  buffer_height=height, stride=width * 4)
        return self.buffers

    def open(self, view=1, width=640, height=400, color=(40, 90, 200), name="sval"):
        """Opens a window and paints it at the size the desktop gives it."""
        self.send("MSG_WINDOW", view=view, width=width, height=height, text=name)
        self.send("MSG_PRESENT", view=view)
        size, _ = self.wait_for("MSG_SIZE", lambda m: m.view == view)
        self.paint(view, size.width, size.height, color)
        state = self.latest.get(("MSG_STATE", view))
        if not state or not state.state & p.STATE_ACTIVE:
            self.wait_for(
                "MSG_STATE", lambda m: m.view == view and m.state & p.STATE_ACTIVE
            )
        return size

    def close(self):
        self.wire.end.close()
        if self.process.poll() is None:
            self.process.terminate()
        self.process.wait(LONG)
