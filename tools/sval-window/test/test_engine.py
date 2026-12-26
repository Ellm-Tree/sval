# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""What Sval's engine makes of its window's words: keys, the input method, the
mouse, popups and the window's state. The keys and clicks of Sval's other tests
are made inside the engine and never pass this way.

  SVAL_PROGRAM=<objdir>/dist/bin/sval python3 -m unittest -v test_engine
"""

import os
import struct
import time
import unittest
from pathlib import Path

import protocol as p
from fake_window import FakeWindow
from keyboard import Keyboard

FIELD = """<input id=f value="alpha beta gamma">
<textarea id=t>one\ntwo</textarea><script>
const field = document.getElementById("f");
field.focus();
field.setSelectionRange(0, 0);
window.heard = [];
for (const type of ["keydown", "keypress", "keyup", "compositionstart",
                    "compositionend", "contextmenu", "mousedown", "mouseup"]) {
  addEventListener(type, e => heard.push({
    type, key: e.key, code: e.code, keyCode: e.keyCode, repeat: e.repeat,
    ctrl: e.ctrlKey, data: e.data, button: e.button, buttons: e.buttons,
    detail: e.detail, location: e.location,
  }), true);
}
</script>"""
AT = "return [field.selectionStart, field.selectionEnd]"
VALUE = "return field.value"
KEYDOWNS = "return heard.filter(e => e.type == 'keydown').map(e => e[arguments[0]])"
TYPES = "return heard.map(e => e.type)"

GREEK = {"a": ("α", "Α"), "x": ("χ", "Χ"), "v": ("ω", "Ω"), "t": ("τ", "Τ")}
FRENCH = {"1": ("&", "1"), "2": ("é", "2")}


class EngineTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.window = FakeWindow(os.environ["SVAL_PROGRAM"])
        cls.addClassCleanup(cls.window.close)

    def setUp(self):
        self.window.open(FIELD)
        self.keys = Keyboard(self.window)


class Keys(EngineTest):
    def test_keys_that_move_the_caret(self):
        for keys, place in [
            (["End"], [16, 16]),
            (["Home"], [0, 0]),
            (["Control_L", "Right"], [5, 5]),
            (["Control_L", "Shift_L", "Right"], [5, 10]),
            (["Shift_L", "End"], [5, 16]),
        ]:
            with self.subTest(keys):
                self.keys.press(*keys)
                self.window.until(AT, place)

    def test_keys_that_delete_a_word(self):
        self.keys.press("End")
        self.keys.press("Control_L", "BackSpace")
        self.window.until(VALUE, "alpha beta ")
        self.keys.press("Home")
        self.keys.press("Control_L", "Delete")
        self.window.until("return field.value.trim()", "beta")

    def test_shortcuts_in_a_layout_with_no_latin_letters(self):
        keys = Keyboard(self.window, GREEK, latin=False)
        keys.press("End")
        keys.press("x")
        self.window.until(VALUE, "alpha beta gammaχ")
        keys.press("Control_L", "a")
        self.window.until(AT, [0, 17])
        tabs = "return gBrowser.tabs.length"
        before = self.window.chrome(tabs)
        keys.press("Control_L", "t")
        self.window.until(tabs, before + 1, chrome=True)
        self.window.chrome("gBrowser.removeTab(gBrowser.selectedTab)")

    def test_key_codes(self):
        for layout, name, code in [
            ({}, "1", 49),
            (FRENCH, "1", 49),
            (GREEK, "a", 65),
            ({}, "KP_7", 103),
            ({}, "KP_Add", 107),
            ({}, "Home", 36),
        ]:
            with self.subTest(name=name, layout=layout):
                self.window.page("heard.length = 0")
                Keyboard(self.window, layout, latin=layout is not GREEK).press(name)
                self.window.until(KEYDOWNS, [code], "keyCode")

    def test_a_held_key_says_that_it_repeats(self):
        self.keys.down("a")
        self.keys.down("a", p.KEY_REPEATS)
        self.keys.up("a")
        self.window.until(KEYDOWNS, [False, True], "repeat")

    def test_a_modifier_counts_itself(self):
        self.keys.press("Control_L")
        self.window.until(
            "return heard.filter(e => e.key == 'Control').map(e => e.ctrl)",
            [True, False],
        )

    def test_keys_that_open_the_context_menu(self):
        for keys in (["Menu"], ["Shift_L", "F10"]):
            with self.subTest(keys):
                self.window.page("heard.length = 0")
                self.keys.press(*keys)
                self.window.until(
                    "return heard.some(e => e.type == 'contextmenu')", True
                )
                self.keys.press("Escape")


class InputMethod(EngineTest):
    def compose(self, text, *clauses, caret=None):
        self.window.send(
            "MSG_PREEDIT",
            p.preedit(text, *clauses) if text else None,
            count=len(text) if caret is None else caret,
        )

    def test_composed_text_goes_in_once(self):
        self.compose("に")
        self.window.until(VALUE, "にalpha beta gamma")
        self.compose("日本", (0, 6, 1))
        self.window.until(VALUE, "日本alpha beta gamma")
        self.compose("")
        self.window.send("MSG_TEXT", text="日本")
        self.window.until(VALUE, "日本alpha beta gamma")

    def test_a_finished_syllable_stays_as_the_next_one_starts(self):
        self.compose("하")
        self.compose("한")
        self.window.send("MSG_TEXT", text="한")
        self.compose("그")
        self.window.until(VALUE, "한그alpha beta gamma")
        self.window.send("MSG_TEXT", text="글")
        self.window.until(VALUE, "한글alpha beta gamma")
        self.window.until(
            TYPES + ".filter(t => t.startsWith('composition'))",
            ["compositionstart", "compositionend"] * 2,
        )

    def test_text_with_no_composition_is_not_one(self):
        self.window.send("MSG_TEXT", text="你好")
        self.window.until(VALUE, "你好alpha beta gamma")
        self.assertNotIn("compositionstart", self.window.page(TYPES))

    def test_long_text_comes_whole(self):
        text = "長い文章を書く。" * 60
        self.window.send("MSG_TEXT", text.encode())
        self.window.until(VALUE, text + "alpha beta gamma")

    def test_a_key_the_method_takes_types_nothing(self):
        self.keys.press("a", flags=p.KEY_TAKEN)
        self.window.until(KEYDOWNS, ["Process"], "key")
        self.assertEqual(self.window.page(KEYDOWNS, "keyCode"), [229])
        self.assertNotIn("keypress", self.window.page(TYPES))
        self.assertEqual(self.window.page(VALUE), "alpha beta gamma")

    def test_leaving_the_field_ends_the_composition(self):
        self.compose("ni")
        self.window.until(VALUE, "nialpha beta gamma")
        since = self.window.mark()
        self.window.page("document.getElementById('t').focus()")
        self.window.wait_for("MSG_INPUT_RESET", since=since)
        self.assertEqual(self.window.page(VALUE), "nialpha beta gamma")

    def test_the_method_learns_where_the_caret_is(self):
        # Between the text's two ends: the place the caret had as the page
        # opened can arrive after the mark.
        inside = 40 + self.window.page(
            "return field.getBoundingClientRect().left"
        ) + self.window.chrome(
            "return gBrowser.selectedBrowser.getBoundingClientRect().left"
        )
        since = self.window.mark()
        self.keys.press("End")
        self.window.until(AT, [16, 16])
        end, _ = self.window.wait_for(
            "MSG_INPUT_PLACE", lambda m: m.x > inside, since
        )
        self.assertGreater(end.height, 0)
        since = self.window.mark()
        self.keys.press("Home")
        self.window.wait_for(
            "MSG_INPUT_PLACE", lambda m: m.x < inside and m.y == end.y, since
        )

    def test_a_password_is_named_as_one(self):
        since = self.window.mark()
        self.window.page("field.type = 'password'; field.blur(); field.focus()")
        GTK_INPUT_PURPOSE_PASSWORD, GTK_INPUT_HINT_PRIVATE = 8, 1 << 11
        self.window.wait_for(
            "MSG_INPUT_AREA",
            lambda m: m.down
            and m.code == GTK_INPUT_PURPOSE_PASSWORD
            and m.state & GTK_INPUT_HINT_PRIVATE,
            since,
        )


class Mouse(EngineTest):
    def place(self, x=300, y=300):
        """Where a point of the page is in the window."""
        return self.window.chrome(
            """const r = gBrowser.selectedBrowser.getBoundingClientRect();
            return [r.left + arguments[0], r.top + arguments[1]]""",
            x, y,
        )

    def button(self, code, down, state=0, count=1, at=None):
        x, y = at or self.place()
        self.window.send("MSG_BUTTON", x=x, y=y, code=code, down=down,
                         state=state, count=count)

    def test_two_buttons_at_once(self):
        # A context menu opens at the pointer on the press, and takes a release
        # that comes once it is open.
        self.window.page(
            "addEventListener('contextmenu', e => e.preventDefault())")
        self.button(1, 1)
        self.button(3, 1, p.MOD_BUTTON1)
        self.button(1, 0, p.MOD_BUTTON1 | p.MOD_BUTTON3)
        self.button(3, 0, p.MOD_BUTTON3)
        self.window.until(
            "return heard.filter(e => e.type.startsWith('mouse'))"
            ".map(e => [e.type, e.button, e.buttons])",
            [["mousedown", 0, 1], ["mousedown", 2, 3], ["mouseup", 0, 2],
             ["mouseup", 2, 0]],
        )

    def test_the_back_and_forward_buttons(self):
        first = self.window.page("return location.href")
        self.window.open("<title>Second</title>")
        second = self.window.page("return location.href")
        self.button(8, 1)
        self.button(8, 0)
        self.window.until("return location.href", first)
        self.button(9, 1)
        self.button(9, 0)
        self.window.until("return location.href", second)

    def test_a_game_holds_the_pointer(self):
        self.window.open("""<body style="height: 100vh"><script>
            window.moved = [];
            onmousedown = () => document.body.requestPointerLock();
            onmousemove = e => document.pointerLockElement &&
              moved.push([e.movementX, e.movementY, e.buttons]);
            </script>""")
        x, y = self.place()
        self.window.send("MSG_MOTION", x=x, y=y)
        since = self.window.mark()
        self.button(1, 1)
        self.button(1, 0, p.MOD_BUTTON1)
        self.window.wait_for("MSG_LOCK_POINTER", lambda m: m.down, since)
        self.window.until("return !!document.pointerLockElement", True)
        # Gecko's own moves, which put the pointer in the middle of the window,
        # are among these and may take the place of one.
        for _ in range(6):
            self.window.send("MSG_MOVED_BY", dx=40, dy=-7.5,
                             state=p.MOD_BUTTON1)
        self.window.until(
            """const real = moved.filter(m => m[0] || m[1]);
            return real.length > 2 &&
              real.every(m => m[0] == 40 && [-7, -8].includes(m[1]) && m[2] == 1)""",
            True,
        )
        self.keys.press("Escape")
        self.window.wait_for("MSG_LOCK_POINTER", lambda m: not m.down, since)
        self.window.until("return document.pointerLockElement", None)

    def test_a_pages_own_cursor(self):
        # The pointer may be over the page as it opens.
        since = self.window.mark()
        self.window.open(
            "<style>html { height: 100%; cursor: url('data:image/svg+xml,"
            '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="16">'
            '<rect width="24" height="16" fill="red"/></svg>'
            "') 5 7, crosshair }"
        )
        x, y = self.place()
        self.window.send("MSG_MOTION", x=x, y=y)
        msg, picture = self.window.wait_for(
            "MSG_CURSOR", lambda m: m.width > 0, since
        )
        self.assertEqual((msg.width, msg.height), (24, 16))
        self.assertEqual((msg.x, msg.y), (5, 7))
        self.assertEqual(picture[:4], b"\xff\0\0\xff")
        self.assertEqual(msg.text, b"crosshair")

    def test_a_double_click_on_the_title_bar_does_what_the_desktop_says(self):
        for action, kind in [(p.CLICK_MINIMIZE, "MSG_MINIMIZE"),
                             (p.CLICK_MENU, "MSG_WINDOW_MENU"),
                             (p.CLICK_MAXIMIZE, "MSG_MAXIMIZE")]:
            with self.subTest(kind):
                self.window.look(double_click=action)
                self.addCleanup(self.window.look)
                since = self.window.mark()
                # The window's top edge, beside the buttons in the header.
                at = self.window.chrome("return [innerWidth * 0.8, 3]")
                for count in (1, 2):
                    self.button(1, 1, count=count, at=at)
                    self.button(1, 0, p.MOD_BUTTON1, count=count, at=at)
                self.window.wait_for(kind, since=since, timeout=10)


class Gestures(EngineTest):
    SCROLLED = "return scrollY"

    def setUp(self):
        self.window.open("""<style>body { margin: 0; height: 9000px }</style>
            <script>window.heard = [];
            for (const type of ["pointerdown", "click"])
              addEventListener(type, e => heard.push([type, e.pointerType]));
            </script>""")
        self.at = dict(zip("xy", self.window.chrome(
            """const r = gBrowser.selectedBrowser.getBoundingClientRect();
            return [r.left + 200, r.top + 200]""")))

    def tearDown(self):
        self.window.page("scrollTo(0, 0)")

    def test_a_wheel_scrolls_the_page(self):
        self.window.send("MSG_SCROLL", dy=1, **self.at)
        self.window.until("return scrollY > 20", True)
        down = self.window.page(self.SCROLLED)
        self.window.send("MSG_SCROLL", dy=-9, **self.at)
        self.window.until(self.SCROLLED, 0)
        self.assertGreater(down, 0)

    def test_two_fingers_on_a_touchpad_scroll_the_page(self):
        self.window.send("MSG_PAN", code=p.GESTURE_BEGIN, dy=10, **self.at)
        for _ in range(8):
            self.window.send("MSG_PAN", code=p.GESTURE_MOVE, dy=20, **self.at)
            time.sleep(0.01)
        self.window.send("MSG_PAN", code=p.GESTURE_END, **self.at)
        self.window.until("return scrollY > 100", True)

    def test_a_pinch_zooms_the_page(self):
        self.window.send("MSG_PINCH", code=p.GESTURE_BEGIN, scale=1.0, **self.at)
        for scale in 1.2, 1.5, 2.0:
            self.window.send("MSG_PINCH", code=p.GESTURE_MOVE, scale=scale, **self.at)
        self.window.send("MSG_PINCH", code=p.GESTURE_END, scale=2.0, **self.at)
        self.window.until("return visualViewport.scale > 1.5", True)

    def test_a_finger_scrolls_the_page(self):
        x, y = self.at["x"], self.at["y"] + 200
        self.window.send("MSG_TOUCH", code=p.GESTURE_BEGIN, count=1, x=x, y=y)
        for step in range(1, 11):
            self.window.send("MSG_TOUCH", code=p.GESTURE_MOVE, count=1, x=x,
                             y=y - step * 20)
            time.sleep(0.01)
        self.window.send("MSG_TOUCH", code=p.GESTURE_END, count=1, x=x, y=y - 200)
        self.window.until("return scrollY > 100", True)

    def test_a_tap_is_a_click(self):
        self.window.send("MSG_TOUCH", code=p.GESTURE_BEGIN, count=2, **self.at)
        self.window.send("MSG_TOUCH", code=p.GESTURE_END, count=2, **self.at)
        self.window.until(
            "return heard", [["pointerdown", "touch"], ["click", "touch"]]
        )


class Dialogs(EngineTest):
    def asked(self, html):
        """Clicks a page's input, and waits for the dialog it asks for."""
        self.window.open(f"""<style>input {{ position: fixed; inset: 0;
            width: 400px; height: 400px }}</style>{html}<script>
            window.heard = [];
            for (const type of ["change", "cancel"])
              document.querySelector("input")
                .addEventListener(type, () => heard.push(type));</script>""")
        x, y = self.window.chrome(
            """const r = gBrowser.selectedBrowser.getBoundingClientRect();
            return [r.left + 200, r.top + 200]""")
        since = self.window.mark()
        for down in 1, 0:
            self.window.send("MSG_BUTTON", x=x, y=y, code=1, count=1, down=down,
                             state=0 if down else p.MOD_BUTTON1)
        return self.window.wait_for("MSG_DIALOG", since=since)

    def test_a_chosen_file_reaches_the_page(self):
        file = Path(self.window.folder, "chosen.txt")
        file.write_text("text")
        msg, _ = self.asked("<input type=file>")
        self.assertEqual(msg.code, p.DIALOG_FILES)
        self.window.send("MSG_DIALOG_DONE", p.fields(addresses=[file.as_uri()]),
                         count=msg.count)
        self.window.until(
            "return [heard, [...document.querySelector('input').files].map(f => f.name)]",
            [["change"], ["chosen.txt"]],
        )

    def test_a_cancelled_dialog_changes_nothing(self):
        msg, _ = self.asked("<input type=file>")
        self.window.send("MSG_DIALOG_DONE", count=msg.count)
        self.window.until(
            "return [heard, document.querySelector('input').files.length]",
            [["cancel"], 0],
        )

    def test_a_chosen_color_reaches_the_page(self):
        msg, _ = self.asked("<input type=color value='#000000'>")
        self.assertEqual(msg.code, p.DIALOG_COLOR)
        self.window.send("MSG_DIALOG_DONE", p.fields(color=0x336699), count=msg.count)
        self.window.until("return document.querySelector('input').value", "#336699")


class Drops(EngineTest):
    def test_a_file_from_another_application(self):
        self.window.open("""<body style="height: 100vh"><script>
            window.names = [];
            ondragover = e => e.preventDefault();
            ondrop = e => {
              e.preventDefault();
              names.push(...[...e.dataTransfer.files].map(f => f.name));
            };</script>""")
        file = Path(self.window.folder, "a file.txt")
        file.write_text("text")
        files = f"{file.as_uri()}\r\n".encode()
        x, y = self.window.chrome(
            """const r = gBrowser.selectedBrowser.getBoundingClientRect();
            return [r.left + 200, r.top + 200]""")
        # A key no portal knows leaves the plain list.
        for offered in [{"text/uri-list": files},
                        {"application/vnd.portal.filetransfer": b"123",
                         "text/uri-list": files}]:
            with self.subTest(list(offered)):
                self.window.page("names.length = 0")
                since = self.window.mark()
                self.window.offer(p.CLIPBOARD_DRAG, offered)
                at = {"x": x, "y": y, "code": p.DRAG_COPY}
                self.window.send("MSG_DRAG_MOTION", down=1, **at)
                self.window.wait_for(
                    "MSG_DRAG_STATUS", lambda m: m.code == p.DRAG_COPY, since)
                self.window.send("MSG_DRAG_DROP", **at)
                self.window.until("return names", ["a file.txt"])


class Window(EngineTest):
    def state(self, state):
        self.window.send("MSG_STATE", state=state)

    def test_a_hidden_window_tells_its_page(self):
        self.state(p.STATE_ACTIVE | p.STATE_HIDDEN)
        self.window.until("return document.visibilityState", "hidden")
        self.state(p.STATE_ACTIVE)
        self.window.until("return document.visibilityState", "visible")

    def test_maximizing_twice_before_the_desktop_answers(self):
        since = self.window.mark()
        self.window.chrome("window.maximize(); window.restore()")
        self.window.wait_for("MSG_MAXIMIZE", lambda m: m.down, since)
        self.window.wait_for("MSG_MAXIMIZE", lambda m: not m.down, since)

    def test_a_new_omarchy_theme_is_noticed(self):
        self.window.chrome(
            """window.themes = 0;
            Services.obs.addObserver(() => window.themes++,
                                     "sval-desktop-colors-changed")"""
        )
        self.window.theme.write_text("tokyo-night")
        self.window.until("return window.themes > 0", True, chrome=True)

    def test_an_application_sval_opens_keeps_none_of_its_settings(self):
        found = os.path.join(self.window.folder, "environment")
        program = os.path.join(self.window.folder, "another-application")
        with open(program, "w") as file:
            file.write(f"#!/bin/sh\nenv > {found}.part\nmv {found}.part {found}\n")
        os.chmod(program, 0o755)
        self.window.chrome(
            """Cc["@mozilla.org/gio-service;1"].getService(Ci.nsIGIOService)
            .createAppFromCommand(arguments[0], "Another application")
            .launchWithURI(Services.io.newURI("mailto:a@example.com"))""",
            program,
        )
        deadline = time.monotonic() + 10
        while not os.path.exists(found) and time.monotonic() < deadline:
            time.sleep(0.05)
        with open(found) as file:
            names = [line.partition("=")[0] for line in file]
        self.assertIn("HOME", names)
        self.assertNotIn("MOZ_HEADLESS", names)
        self.assertNotIn("SVAL_WINDOW_FD", names)

    def test_the_window_learns_that_a_page_is_solid(self):
        # The desktop draws what is behind the window under every part that is
        # not named, for each picture.
        box = self.window.chrome(
            """const box = gBrowser.selectedBrowser.getBoundingClientRect();
            const scale = window.devicePixelRatio;
            return [box.x, box.y, box.right, box.bottom].map(n => n * scale);"""
        )
        middle = ((box[0] + box[2]) / 2, (box[1] + box[3]) / 2)

        def solid():
            named = [data for kind, msg, data in self.window.messages
                     if kind == "MSG_OPAQUE" and msg.view == self.window.view]
            return any(
                left <= middle[0] < left + width and top <= middle[1] < top + height
                for left, top, width, height in struct.iter_unpack(
                    "<4i", (named and named[-1]) or b""
                )
            )

        deadline = time.monotonic() + 10
        while not solid() and time.monotonic() < deadline:
            time.sleep(0.05)
        self.assertTrue(solid(), "the middle of the page")

    def test_a_popup_names_the_room_for_its_shadow(self):
        since = self.window.mark()
        self.window.chrome(
            "document.getElementById('unified-extensions-button').click()"
        )
        popup, _ = self.window.wait_for("MSG_POPUP", lambda m: m.count > 0, since)
        self.assertEqual(popup.parent, self.window.view)
        content = [popup.x + popup.count, popup.x + popup.width - popup.count]
        self.assertGreaterEqual(content[0], 0)
        self.assertLessEqual(content[1], self.window.size[0])
        self.keys.press("Escape")
        self.window.wait_for("MSG_HIDE", lambda m: m.view == popup.view, since)


if __name__ == "__main__":
    unittest.main()
