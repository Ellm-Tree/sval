# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

"""Stands where sval-window starts the engine, and hands the engine's end of
the socket to the test that waits at the path given."""

import os
import signal
import socket
import sys

with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as test:
    test.connect(sys.argv[1])
    socket.send_fds(test, [b"engine"], [int(os.environ["SVAL_WINDOW_FD"])])
signal.pause()
