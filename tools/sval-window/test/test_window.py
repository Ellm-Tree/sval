# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""What a user's hands and the desktop make of sval-window: its windows,
popups, keys, clicks and clipboard, with a script for the engine.

  SVAL_WINDOW=<folder>/sval-window python3 -m unittest -v test_window
"""

import os
import re
import shutil
import struct
import subprocess
import tempfile
import time
import unittest
import zlib
from pathlib import Path

import protocol as p
from fake_engine import Desktop, FakeEngine
from mouse import LEFT, RIGHT

BLUE, RED = (40, 90, 200), (230, 30, 30)


class WindowTest(unittest.TestCase):
    scale = 1

    @classmethod
    def setUpClass(cls):
        cls.desktop = Desktop(cls.scale)
        cls.addClassCleanup(cls.desktop.close)

    def setUp(self):
        self.engine = FakeEngine(self.desktop, os.environ["SVAL_WINDOW"])
        self.addCleanup(self.engine.close)

    def until(self, read, expected, what=""):
        deadline = time.monotonic() + 10
        while (value := read()) != expected:
            if time.monotonic() > deadline:
                self.fail(f"{what} gave {value!r}, not {expected!r}")
            time.sleep(0.05)

    def keys(self, *words):
        self.desktop.run("wtype", *words)

    def key(self, down=1):
        msg, _ = self.engine.wait_for("MSG_KEY", lambda m: m.down == down)
        return msg


class Windows(WindowTest):
    def test_the_engine_learns_the_desktop_first(self):
        told = {m.type: m for m in self.engine.drain(1)}
        screen = told[p.MSG_SCREEN]
        self.assertEqual((screen.width, screen.height), (1280, 800))
        self.assertGreater(told[p.MSG_LOOK].look.drag_threshold, 0)
        # The last of the layouts, which the engine waits for.
        self.assertEqual(told[p.MSG_MODIFIER].fourcc, 0)

    def test_a_picture_fills_the_window(self):
        size = self.engine.open()
        self.assertEqual((size.width, size.height), (640, 400))
        self.until(
            lambda: (b := self.desktop.box(bytes(BLUE))) and (b[2] - b[0]), 640,
            "the picture's width",
        )

    def awake(self):
        return [w["app_id"] for w in self.desktop.windows()
                if w["idle_inhibitors"]["application"] == "enabled"]

    def test_the_screen_stays_on_after_the_window_that_asked_closes(self):
        self.engine.open(view=1, name="one")
        self.engine.open(view=2, name="two")
        self.engine.send("MSG_KEEP_AWAKE", down=1)
        self.until(lambda: len(self.awake()), 1, "windows keeping it on")
        asked = self.awake()[0]
        self.engine.send("MSG_HIDE", view={"one": 1, "two": 2}[asked])
        other = {"one": "two", "two": "one"}[asked]
        self.until(self.awake, [other], "the window keeping it on")
        self.engine.send("MSG_KEEP_AWAKE", down=0)
        self.until(self.awake, [], "windows keeping it on")
        self.assertNotIn("inhibitor cookie", self.desktop.tail())

    def test_gtk_knows_the_renderer_it_is_asked_for(self):
        self.engine.open()
        self.assertNotIn("Gsk-WARNING", self.desktop.tail())

    def test_blur_is_asked_for_on_any_gtk(self):
        self.engine.send("MSG_BLUR", view=1, down=1)
        self.engine.open()
        self.engine.send("MSG_BLUR", view=1, down=1)
        self.engine.paint(1, 640, 400, RED)
        self.until(lambda: self.desktop.box(bytes(RED)) is not None, True, "red")

    def test_a_picture_shows_with_its_solid_part_named(self):
        size = self.engine.open()
        for rects in ([(0, 50, size.width, size.height - 50)], [(0, 0, 9999, 9999)], []):
            solid = b"".join(struct.pack("<4i", *rect) for rect in rects)
            self.engine.send("MSG_OPAQUE", solid or None, view=1)
            for color in (RED, BLUE):
                self.engine.paint(1, size.width, size.height, color)
                self.until(
                    lambda: (b := self.desktop.box(bytes(color))) and (b[3] - b[1]),
                    400, "the picture's height",
                )

    def test_the_engine_learns_when_the_window_draws(self):
        size = self.engine.open()
        self.engine.drain()
        before = time.monotonic() * 1e6
        self.engine.paint(1, size.width, size.height, RED)
        clock, _ = self.engine.wait_for("MSG_FRAME_CLOCK")
        self.assertGreaterEqual(clock.x, before)
        self.assertLessEqual(clock.x, time.monotonic() * 1e6)
        self.assertGreater(clock.y, 0)

    def test_a_long_session_leaves_little_waiting_on_the_desktop(self):
        # A picture from memory is one GTK draws itself. The desktop ends the
        # connection of a window that has too much to be told as it closes.
        desktop = Desktop(rate=600)
        self.addCleanup(desktop.close)
        desktop.environment["WAYLAND_DEBUG"] = "client"
        engine = FakeEngine(desktop, os.environ["SVAL_WINDOW"])
        self.addCleanup(engine.close)
        size = engine.open(width=60, height=40)
        engine.drain()
        for n in range(2500):
            engine.paint(1, size.width, size.height, (n % 200, 9, 9))
            engine.wait_for("MSG_FRAME_CLOCK")
        engine.settle()
        said = Path(desktop.log.name).read_text(errors="replace")
        waiting = set()
        for made, gone in re.findall(
            r"new id wl_callback[@#](\d+)|delete_id\((\d+)\)", said
        ):
            waiting.add(made) if made else waiting.discard(gone)
        self.assertLess(len(waiting), 1500)

    def test_a_replaced_picture_comes_back(self):
        size = self.engine.open()
        self.engine.paint(1, size.width, size.height, RED)
        self.engine.wait_for("MSG_RELEASE", lambda m: m.buffer == 1)

    def test_the_desktop_knows_each_window_by_its_name(self):
        self.engine.open()
        self.engine.send("MSG_TITLE", view=1, text="Example Domain")
        self.engine.open(view=2, width=320, height=180, name="sval-pip")
        self.until(
            lambda: sorted((w["app_id"], w["name"]) for w in self.desktop.windows()),
            [("sval", "Example Domain"), ("sval-pip", "Sval")],
        )

    def test_a_new_size_is_asked_of_the_engine(self):
        self.engine.open()
        self.desktop.tell("resize", "set", "800", "500")
        self.engine.wait_for(
            "MSG_SIZE", lambda m: (m.width, m.height) == (800, 500)
        )

    def test_fullscreen_and_back(self):
        self.engine.open()
        self.engine.send("MSG_FULLSCREEN", view=1, down=1)
        self.engine.wait_for("MSG_STATE", lambda m: m.state & p.STATE_FULLSCREEN)
        self.engine.send("MSG_FULLSCREEN", view=1, down=0)
        self.engine.wait_for(
            "MSG_STATE", lambda m: not m.state & p.STATE_FULLSCREEN
        )

    def test_the_engine_brings_another_of_its_windows_forward(self):
        self.engine.open()
        self.engine.open(view=2, name="second")
        self.engine.settle()
        # No click or key goes before it, as when a page asks.
        self.engine.send("MSG_PRESENT", view=1)
        self.engine.wait_for(
            "MSG_STATE", lambda m: m.view == 1 and m.state & p.STATE_ACTIVE
        )

    def test_a_window_opens_behind_the_one_in_use(self):
        self.engine.open()
        self.engine.drain()
        self.engine.send("MSG_WINDOW", view=2, width=400, height=300, text="agent")
        self.engine.send("MSG_PRESENT", view=2, down=1)
        told = self.engine.drain(1)
        self.assertIn(2, [m.view for m in told if m.type == p.MSG_SIZE])
        self.assertEqual(
            [(m.view, m.state) for m in told if m.type == p.MSG_STATE
             and (m.view == 1 or m.state & p.STATE_ACTIVE)], [],
            "neither window hears of the keyboard's trip",
        )
        self.assertEqual(
            [w["app_id"] for w in self.desktop.windows() if w["focused"]], ["sval"]
        )
        # It is a window like any other from then on.
        self.engine.send("MSG_PRESENT", view=2)
        self.engine.wait_for(
            "MSG_STATE", lambda m: m.view == 2 and m.state & p.STATE_ACTIVE
        )

    def test_the_engine_decides_whether_a_window_closes(self):
        self.engine.open()
        self.desktop.tell("kill")
        self.engine.wait_for("MSG_CLOSE")
        self.assertEqual(len(self.desktop.windows()), 1)
        self.engine.send("MSG_HIDE", view=1)
        self.until(self.desktop.windows, [])


class ScaledWindows(WindowTest):
    scale = 1.5

    def test_the_picture_is_asked_for_in_device_pixels(self):
        size = self.engine.open()
        if size.scale != 1.5:
            size, _ = self.engine.wait_for("MSG_SIZE", lambda m: m.scale == 1.5)
            self.engine.paint(1, size.width, size.height, BLUE)
        self.assertEqual((size.width, size.height), (960, 600))


class Popups(WindowTest):
    ROOM = 40

    def popup(self, x, y, width=240, height=160):
        """Opens a popup whose box is at x, y in the window, with room for a
        shadow round it."""
        room = self.ROOM
        width, height = width + 2 * room, height + 2 * room
        self.engine.send("MSG_POPUP", view=9, parent=1, x=x - room, y=y - room,
                         width=width, height=height, scale=1.0, count=room)
        self.engine.paint(9, width, height, RED, room)

    def place(self):
        """Where the popup's box is in the window, once both are drawn."""
        window = self.desktop.windows()[0]["rect"]
        box = self.desktop.box(bytes(RED))
        return box and (box[0] - window["x"], box[1] - window["y"],
                        box[2] - box[0], box[3] - box[1])

    def test_a_popup_is_where_the_engine_put_it(self):
        self.engine.open()
        self.popup(100, 60)
        self.until(self.place, (100, 60, 240, 160))

    def test_the_shadow_may_pass_the_edge_of_the_screen(self):
        self.engine.open(width=1280, height=800)
        self.desktop.tell("move", "position", "0", "0")
        for x, y in [(1280 - 240 - 4, 60), (4, 60), (600, 800 - 160 - 4)]:
            with self.subTest(x=x, y=y):
                self.popup(x, y)
                self.until(self.place, (x, y, 240, 160))

    def test_a_popup_opens_again_after_it_closed(self):
        self.engine.open()
        self.popup(100, 60)
        self.until(self.place, (100, 60, 240, 160))
        self.engine.send("MSG_HIDE", view=9)
        self.until(self.place, None)
        self.popup(200, 100)
        self.until(self.place, (200, 100, 240, 160))
        self.assertNotIn(
            p.MSG_DISMISS, [m.type for m in self.engine.drain()]
        )


class Keys(WindowTest):
    def setUp(self):
        super().setUp()
        self.engine.open()

    def write(self, **fields):
        """Has the engine focus something to write in."""
        self.engine.send("MSG_INPUT_AREA", view=1, down=1, **fields)
        self.engine.settle()

    def test_a_key_says_what_it_types(self):
        self.keys("a")
        msg = self.key()
        self.assertEqual((msg.text, msg.key.own), (b"a", ord("a")))
        self.assertEqual(self.key(down=0).text, b"a")

    def test_a_modifier_counts_itself(self):
        self.keys("-M", "ctrl", "-k", "Right", "-m", "ctrl")
        msg, _ = self.engine.wait_for("MSG_KEY", lambda m: m.code == 0xFF53)
        self.assertTrue(msg.state & p.MOD_CONTROL)

    def test_a_held_key_repeats(self):
        self.keys("-P", "x", "-s", "1200", "-p", "x")
        self.assertFalse(self.key().key.flags & p.KEY_REPEATS)
        self.assertTrue(self.key().key.flags & p.KEY_REPEATS)

    def test_a_dead_key_and_a_letter_make_one_character(self):
        self.write()
        self.keys("-k", "dead_acute", "-k", "e")
        dead = self.key()
        self.assertTrue(dead.key.flags & p.KEY_TAKEN)
        self.assertTrue(dead.key.flags & p.KEY_COMPOSES)
        letter = self.key()
        self.assertEqual(letter.text.decode(), "é")
        self.assertFalse(letter.key.flags & p.KEY_TAKEN)

    def test_keys_after_leaving_the_text_are_plain(self):
        self.write()
        self.keys("-k", "dead_acute")
        self.key()
        self.engine.send("MSG_INPUT_AREA", view=1, down=0)
        self.engine.settle()
        self.keys("-k", "e")
        msg, _ = self.engine.wait_for("MSG_KEY", lambda m: m.down and m.text == b"e")
        self.assertFalse(msg.key.flags & p.KEY_TAKEN)


class Pointer(WindowTest):
    def setUp(self):
        super().setUp()
        self.engine.open()
        window = self.desktop.windows()[0]["rect"]
        # sway counts from the screen's corner until it has settled the window.
        def place():
            self.desktop.mouse.move(window["x"] + 90, window["y"] + 40)
            self.desktop.mouse.move(window["x"] + 100, window["y"] + 50)
            msg = [m for m in self.engine.drain(0.1) if m.type == p.MSG_MOTION][-1:]
            return [(round(m.x), round(m.y)) for m in msg]

        self.until(place, [(100, 50)])

    def button(self):
        msg, _ = self.engine.wait_for("MSG_BUTTON")
        return msg.code, msg.down

    def test_two_buttons_at_once(self):
        for button, code, down in [(LEFT, 1, 1), (RIGHT, 3, 1), (LEFT, 1, 0),
                                   (RIGHT, 3, 0)]:
            self.desktop.mouse.press(button, down)
            self.assertEqual(self.button(), (code, down))

    def test_a_held_pointer_stays_and_tells_how_the_mouse_moved(self):
        self.engine.send("MSG_LOCK_POINTER", view=1, down=1)
        self.engine.settle()
        # Far enough to leave the screen.
        for _ in range(4):
            self.desktop.mouse.move_by(500, -20)
            msg, _ = self.engine.wait_for("MSG_MOVED_BY")
            self.assertEqual((msg.dx, msg.dy), (500, -20))
        self.engine.send("MSG_LOCK_POINTER", view=1)
        self.engine.settle()
        self.desktop.mouse.move_by(5, 5)
        msg, _ = self.engine.wait_for("MSG_MOTION")
        self.assertEqual((round(msg.x), round(msg.y)), (105, 55))

    def test_a_double_click_is_counted(self):
        counts = []
        for _ in range(2):
            self.desktop.mouse.press(LEFT)
            counts.append(self.engine.wait_for("MSG_BUTTON")[0].count)
            self.desktop.mouse.press(LEFT, False)
            self.engine.wait_for("MSG_BUTTON", lambda m: not m.down)
        self.assertEqual(counts, [1, 2])


    def test_a_wheel_counts_its_steps(self):
        self.desktop.mouse.scroll(2)
        msg, _ = self.engine.wait_for("MSG_SCROLL")
        self.assertEqual((msg.dx, msg.dy, msg.count), (0, 2, 0))


class Dialogs(WindowTest):
    def setUp(self):
        super().setUp()
        self.engine.open()

    def ask(self, code, **fields):
        """Opens a dialog named Pick over the window, and waits for it."""
        self.engine.send("MSG_DIALOG", p.fields(title="Pick", **fields), view=1,
                         code=code, count=7)
        self.until(
            lambda: [w["name"] for w in self.desktop.windows() if w["focused"]],
            ["Pick"], "the window in front",
        )

    def answer(self):
        return self.engine.wait_for("MSG_DIALOG_DONE", lambda m: m.count == 7)[1]

    def test_a_color_is_answered(self):
        self.ask(p.DIALOG_COLOR, color=0x336699)
        self.keys("-M", "alt", "-k", "s", "-m", "alt")
        self.assertEqual(self.answer(), p.fields(color=0x336699))

    def test_a_dialog_closed_answers_nothing(self):
        for code in p.DIALOG_COLOR, p.DIALOG_FILES:
            with self.subTest(code):
                self.ask(code)
                self.keys("-k", "Escape")
                self.assertIsNone(self.answer())
                self.until(lambda: len(self.desktop.windows()), 1, "the windows")


class Resizing(WindowTest):
    def test_the_window_never_shows_a_size_the_page_has_not_drawn(self):
        self.engine.open()
        self.engine.drain()
        drawn = {(640, 400)}
        for width, height in [(700, 430), (820, 500), (760, 620), (500, 300)]:
            # sway drops a size asked for as it takes in the last one.
            self.engine.drain(0.2)
            self.desktop.tell("resize", "set", str(width), str(height))
            while True:
                size, _ = self.engine.wait_for("MSG_SIZE")
                # A page takes a moment to draw.
                time.sleep(0.03)
                drawn.add((size.width, size.height))
                self.engine.paint(1, size.width, size.height, BLUE)
                left, top, right, bottom = self.desktop.box(bytes(BLUE))
                self.assertIn((right - left, bottom - top), drawn)
                if (size.width, size.height) == (width, height):
                    break


    def test_the_engine_sizes_its_window_many_times_over(self):
        self.engine.open()
        for step in range(40):
            width, height = 420 + step * 11, 600 - step * 7
            self.engine.send("MSG_WINDOW", view=1, width=width, height=height)
            size = None
            while size != (width, height):
                msg, _ = self.engine.wait_for("MSG_SIZE")
                size = msg.width, msg.height
                self.engine.paint(1, *size, BLUE)


class Fallback(unittest.TestCase):
    """sval-window where it has no GTK to open windows with."""

    SAYS = "echo missing=$SVAL_WINDOW_MISSING fd=$SVAL_WINDOW_FD"

    def started(self, folder, **environment):
        return subprocess.run(
            [os.path.join(folder, "sval-window"), "sh", "-c", self.SAYS],
            env={**os.environ, **environment}, stdout=subprocess.PIPE, check=True,
            stderr=subprocess.DEVNULL, timeout=15, text=True,
        ).stdout.strip()

    def setUp(self):
        self.folder = tempfile.mkdtemp(prefix="sval-fallback-")
        self.addCleanup(shutil.rmtree, self.folder)
        shutil.copy(os.environ["SVAL_WINDOW"], self.folder)

    def test_without_its_library(self):
        self.assertEqual(self.started(self.folder), "missing=1 fd=")

    @unittest.skipUnless(shutil.which("cc"), "it makes a library")
    def test_with_a_gtk_that_lacks_what_it_needs(self):
        library = Path(os.environ["SVAL_WINDOW"]).with_name("libsval-window.so")
        shutil.copy(library, self.folder)
        old = Path(self.folder, "old")
        old.mkdir()
        subprocess.run(["cc", "-shared", "-o", old / "libgtk-4.so.1", "-x", "c",
                        "/dev/null"], check=True)
        self.assertEqual(
            self.started(self.folder, LD_LIBRARY_PATH=str(old)), "missing=1 fd="
        )


class Clipboard(WindowTest):
    def setUp(self):
        super().setUp()
        self.engine.open()

    def test_copying_out(self):
        # A desktop gives the clipboard to a window the user has touched.
        self.keys("a")
        self.engine.wait_for("MSG_KEY")
        self.engine.send("MSG_CLIPBOARD_ADD", "Zürich".encode(),
                         code=p.CLIPBOARD_COPY, text="text/plain;charset=utf-8")
        self.engine.send("MSG_CLIPBOARD_SET", code=p.CLIPBOARD_COPY)
        self.until(
            lambda: self.desktop.run("wl-paste", "-n", "-t",
                                     "text/plain;charset=utf-8", check=False),
            "Zürich".encode(),
        )

    def test_a_copied_picture_comes_in_other_formats_too(self):
        def chunk(kind, data):
            return (struct.pack(">I", len(data)) + kind + data
                    + struct.pack(">I", zlib.crc32(kind + data)))

        png = (b"\x89PNG\r\n\x1a\n"
               + chunk(b"IHDR", struct.pack(">2I5B", 1, 1, 8, 2, 0, 0, 0))
               + chunk(b"IDAT", zlib.compress(b"\0\xff\0\0")) + chunk(b"IEND", b""))
        self.keys("a")
        self.key()
        self.engine.send("MSG_CLIPBOARD_ADD", png, code=p.CLIPBOARD_COPY,
                         text="image/png")
        self.engine.send("MSG_CLIPBOARD_SET", code=p.CLIPBOARD_COPY)
        self.until(
            lambda: b"image/jpeg" in self.desktop.run("wl-paste", "--list-types",
                                                     check=False).split(),
            True, "the formats",
        )
        self.assertEqual(
            self.desktop.run("wl-paste", "-n", "-t", "image/png"), png
        )
        self.assertEqual(
            self.desktop.run("wl-paste", "-n", "-t", "image/jpeg")[:2], b"\xff\xd8"
        )

    def test_pasting_in(self):
        self.desktop.run("wl-copy", "-t", "text/plain;charset=utf-8",
                         data="from elsewhere".encode())
        _, types = self.engine.wait_for(
            "MSG_CLIPBOARD_OFFER", lambda m: m.code == p.CLIPBOARD_COPY
        )
        self.assertIn(b"text/plain;charset=utf-8", types.split(b"\n"))
        self.engine.send("MSG_CLIPBOARD_READ", code=p.CLIPBOARD_COPY, count=7,
                         text="text/plain;charset=utf-8")
        _, data = self.engine.wait_for("MSG_CLIPBOARD_DATA", lambda m: m.count == 7)
        self.assertEqual(data, b"from elsewhere")


del WindowTest  # Only its subclasses hold tests.

if __name__ == "__main__":
    unittest.main()
