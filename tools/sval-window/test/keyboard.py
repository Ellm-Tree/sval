# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Keys as sval-window sends them: a keyval, a hardware code and what the key
types alone, with Shift and in a layout with Latin letters."""

import protocol as p

# Hardware codes, and the keys of a US layout.
CODES = {
    "Escape": 9, "1": 10, "2": 11, "3": 12, "BackSpace": 22, "Tab": 23,
    "q": 24, "w": 25, "e": 26, "r": 27, "t": 28, "a": 38, "s": 39, "d": 40,
    "f": 41, "g": 42, "h": 43, "x": 53, "c": 54, "v": 55, "b": 56,
    "Return": 36, "Control_L": 37, "Shift_L": 50, "Alt_L": 64, "space": 65,
    "F10": 76, "KP_7": 79, "KP_Add": 86, "KP_1": 87, "Home": 110, "Up": 111,
    "Prior": 112, "Left": 113, "Right": 114, "End": 115, "Down": 116,
    "Next": 117, "Insert": 118, "Delete": 119, "Menu": 135, "Back": 166,
}
KEYVALS = {
    "BackSpace": 0xFF08, "Tab": 0xFF09, "Return": 0xFF0D, "Escape": 0xFF1B,
    "Home": 0xFF50, "Left": 0xFF51, "Up": 0xFF52, "Right": 0xFF53,
    "Down": 0xFF54, "Prior": 0xFF55, "Next": 0xFF56, "End": 0xFF57,
    "Insert": 0xFF63, "Menu": 0xFF67, "KP_Add": 0xFFAB, "KP_1": 0xFFB1,
    "KP_7": 0xFFB7, "F10": 0xFFC7, "Shift_L": 0xFFE1, "Control_L": 0xFFE3,
    "Alt_L": 0xFFE9, "Delete": 0xFFFF, "space": 0x20, "Back": 0x1008FF26,
}
SHIFTED = {"1": "!", "2": "@", "3": "#"}
NUMPAD = {"KP_1": "1", "KP_7": "7", "KP_Add": "+"}
MODIFIERS = {
    "Control_L": p.MOD_CONTROL, "Shift_L": p.MOD_SHIFT, "Alt_L": p.MOD_ALT,
}


class Keyboard:
    """A layout maps a US key to what it types alone and with Shift."""

    def __init__(self, window, layout=None, latin=True):
        self.window, self.layout, self.latin = window, layout or {}, latin
        self.held = 0

    def _send(self, name, down, flags):
        us = NUMPAD.get(name) or (" " if name == "space" else name)
        types = len(us) == 1
        plain, shifted = self.layout.get(
            name, (us, SHIFTED.get(us, us.upper())) if types else ("", "")
        )
        typed = shifted if self.held & p.MOD_SHIFT else plain
        keyval = KEYVALS.get(name)
        if keyval is None:
            point = ord(typed)
            keyval = point if point < 0x100 else 0x01000000 + point
        info = {"plain_keyval": keyval, "flags": flags}
        if types:
            info |= {"own": ord(typed), "plain": ord(plain),
                     "shifted": ord(shifted)}
            if name not in NUMPAD:
                info |= {"latin": ord(us),
                         "latin_shifted": ord(SHIFTED.get(us, us.upper()))}
            if not self.latin:
                info["flags"] |= p.KEY_HAS_LATIN
        self.window.send(
            "MSG_KEY", code=keyval, count=CODES[name], down=down,
            state=self.held, text=typed, key=info,
        )

    def down(self, name, flags=0):
        self.held |= MODIFIERS.get(name, 0)
        self._send(name, 1, flags)

    def up(self, name):
        self.held &= ~MODIFIERS.get(name, 0)
        self._send(name, 0, 0)

    def press(self, *names, flags=0):
        """Presses the last key with the others held."""
        for name in names[:-1]:
            self.down(name)
        self.down(names[-1], flags)
        self.up(names[-1])
        for name in reversed(names[:-1]):
            self.up(name)
