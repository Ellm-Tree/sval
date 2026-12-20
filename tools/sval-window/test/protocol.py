# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""SvalWindowProtocol.h for the tests, read from the header itself so that the
two can't differ."""

import ctypes
import os
import re
import socket
import struct
from pathlib import Path

HEADER = (
    Path(__file__).resolve().parents[3] / "chrome/widget/gtk/SvalWindowProtocol.h"
)

TYPES = {
    "uint32_t": ctypes.c_uint32,
    "int32_t": ctypes.c_int32,
    "uint64_t": ctypes.c_uint64,
    "double": ctypes.c_double,
    "char": ctypes.c_char,
}


def _read():
    text = re.sub(r"/\*.*?\*/", "", HEADER.read_text(), flags=re.S)
    values = {}
    for body in re.findall(r"\benum \{(.*?)\}", text, flags=re.S):
        following = 0
        for entry in filter(None, (e.strip() for e in body.split(","))):
            name, _, given = (part.strip() for part in entry.partition("="))
            values[name] = int(given, 0) if given else following
            following = values[name] + 1
    structs = dict(TYPES)
    for body, name in re.findall(r"typedef struct \{(.*?)\} (\w+);", text, flags=re.S):
        fields = []
        for line in filter(None, (f.strip() for f in body.split(";"))):
            kind, names = line.split(None, 1)
            for field in (n.strip() for n in names.split(",")):
                length = re.fullmatch(r"(\w+)\[(\d+)\]", field)
                if length:
                    fields.append(
                        (length[1], structs[kind] * int(length[2]))
                    )
                else:
                    fields.append((field, structs[kind]))
        structs[name] = type(name, (ctypes.Structure,), {"_fields_": fields})
    return values, structs


VALUES, _STRUCTS = _read()
Msg = _STRUCTS["Msg"]
KeyInfo = _STRUCTS["KeyInfo"]
LookInfo = _STRUCTS["LookInfo"]
PreeditClause = _STRUCTS["PreeditClause"]
globals().update(VALUES)

NAMES = {v: k for k, v in VALUES.items() if k.startswith("MSG_")}


class Wire:
    """One end of the conversation."""

    def __init__(self, end):
        self.end = end

    def send(self, kind, data=None, **fields):
        msg = Msg(type=VALUES[kind])
        for name, value in fields.items():
            if name == "text":
                value = value.encode()
            if isinstance(value, dict):
                value = {"key": KeyInfo, "look": LookInfo}[name](**value)
            setattr(msg, name, value)
        if data is None:
            self.end.send(bytes(msg))
            return
        fd = os.memfd_create("test")
        try:
            os.write(fd, data)
            socket.send_fds(self.end, [bytes(msg)], [fd])
        finally:
            os.close(fd)

    def receive(self, timeout):
        """The next message and the data attached to it, or None."""
        self.end.settimeout(timeout)
        try:
            raw, fds, _, _ = socket.recv_fds(self.end, ctypes.sizeof(Msg), 1)
        except TimeoutError:
            return None
        if not raw:
            raise EOFError("the other end is gone")
        data = None
        if fds:
            size = os.fstat(fds[0]).st_size
            data = os.pread(fds[0], size, 0) if size > 0 else b""
            os.close(fds[0])
        return Msg.from_buffer_copy(raw), data


def preedit(text, *clauses):
    """What MSG_PREEDIT attaches. A clause is a start and an end in bytes, and
    its underline."""
    body = text.encode()
    packed = b"".join(
        bytes(PreeditClause(start=start, end=end, underline=underline))
        for start, end, underline in clauses
    )
    return struct.pack("I", len(clauses)) + packed + body


def _ends(parts, align):
    """A GVariant container of parts whose lengths vary: each starts on a
    multiple of align, and where each ends is listed at the end."""
    body, ends = b"", []
    for part in parts:
        body += b"\0" * (-len(body) % align) + part
        ends.append(len(body))
    return body, ends


def _listed(body, ends):
    for size, code in (1, "B"), (2, "H"), (4, "I"):
        if len(body) + size * len(ends) < 1 << 8 * size:
            return body + struct.pack(f"<{len(ends)}{code}", *ends)
    raise ValueError("too long")


def _variant(value):
    """What a dialog's fields hold: a number, a text, texts or pairs of them."""
    if isinstance(value, int):
        return struct.pack("<I", value), b"u"
    if isinstance(value, str):
        return value.encode() + b"\0", b"s"
    if value and isinstance(value[0], tuple):
        pairs = []
        for pair in value:
            first, second = (text.encode() + b"\0" for text in pair)
            pairs.append(_listed(first + second, [len(first)]))
        return _listed(*_ends(pairs, 1)), b"a(ss)"
    return _listed(*_ends([text.encode() + b"\0" for text in value], 1)), b"as"


def fields(**values):
    """The a{sv} GVariant a dialog is asked with and answers."""
    entries = []
    for key, value in values.items():
        name = key.encode() + b"\0"
        data, kind = _variant(value)
        entry = name + b"\0" * (-len(name) % 8) + data + b"\0" + kind
        entries.append(_listed(entry, [len(name)]))
    return _listed(*_ends(entries, 8))
