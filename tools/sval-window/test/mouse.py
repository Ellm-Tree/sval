# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""A mouse for the test's desktop, held for as long as the object is: a Wayland
client that speaks the little of wlr-virtual-pointer-unstable-v1 it needs."""

import socket
import struct
import time

LEFT, RIGHT, MIDDLE = 0x110, 0x111, 0x112


class Mouse:
    def __init__(self, path, width, height):
        self.size = width, height
        self.wire = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        self.wire.connect(path)
        self._send(1, 1, struct.pack("I", 2))  # wl_display.get_registry
        names = {}
        for interface, name, version in self._globals():
            names[interface] = name, version
        self._bind(names, "zwlr_virtual_pointer_manager_v1", 4)
        # create_virtual_pointer, on the desktop's one seat
        self._send(4, 0, struct.pack("II", 0, 5))
        self._sync(6)

    def _send(self, target, opcode, body=b""):
        self.wire.sendall(
            struct.pack("II", target, (8 + len(body)) << 16 | opcode) + body
        )

    def _bind(self, names, interface, new):
        text = interface.encode() + b"\0"
        text += b"\0" * (-len(text) % 4)
        self._send(2, 0, struct.pack("II", names[interface][0], len(interface) + 1)
                   + text + struct.pack("II", 1, new))

    def _events(self):
        while True:
            target, size = struct.unpack("II", self._read(8))
            yield target, size & 0xFFFF, self._read((size >> 16) - 8)

    def _read(self, length):
        data = b""
        while len(data) < length:
            more = self.wire.recv(length - len(data))
            if not more:
                raise EOFError("the desktop is gone")
            data += more
        return data

    def _globals(self):
        self._send(1, 0, struct.pack("I", 3))  # wl_display.sync
        for target, _, body in self._events():
            if target == 3:
                return
            if target == 2:
                name, length = struct.unpack("II", body[:8])
                end = 8 + length + -length % 4
                yield (body[8 : 7 + length].decode(), name,
                       struct.unpack("I", body[end : end + 4])[0])

    def _sync(self, new):
        self._send(1, 0, struct.pack("I", new))
        for target, _, body in self._events():
            if target == new:
                return
            if target == 1 and len(body) > 8:
                raise RuntimeError(f"the desktop refused: {body[12:]!r}")

    def _time(self):
        return int(time.monotonic() * 1000) & 0xFFFFFFFF

    def move(self, x, y):
        self._send(5, 1, struct.pack("IIIII", self._time(), int(x), int(y),
                                     *self.size))
        self._send(5, 4)

    def move_by(self, dx, dy):
        self._send(5, 0, struct.pack("Iii", self._time(), int(dx * 256),
                                     int(dy * 256)))
        self._send(5, 4)

    def scroll(self, steps):
        # axis_discrete on the vertical axis, 15 to a step as a wheel has it
        self._send(5, 5, struct.pack("I", 0))
        self._send(5, 7, struct.pack("IIii", self._time(), 0, steps * 15 * 256,
                                     steps))
        self._send(5, 4)

    def press(self, button, down=True):
        self._send(5, 2, struct.pack("III", self._time(), button, int(down)))
        self._send(5, 4)

    def close(self):
        self.wire.close()
