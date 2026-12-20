/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalWindowProgram_h_
#define SvalWindowProgram_h_

#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/socket.h>
#include <unistd.h>

#include "mozilla/widget/SvalWindowProtocol.h"

// On Linux Sval's windows are sval-window's, which starts this program again
// to draw them. Whatever starts Sval starts this program, an update and
// Sval's own restart included, so it hands over to sval-window here, and
// returns where there are no windows to show or sval-window is its parent.
inline void SvalOpenWindowProgram(int argc, char* argv[]) {
  if (const char* number = getenv(SVAL_WINDOW_FD_ENV)) {
    int type = 0;
    socklen_t size = sizeof(type);
    if (getsockopt(atoi(number), SOL_SOCKET, SO_TYPE, &type, &size) == 0 &&
        type == SOCK_SEQPACKET) {
      return;
    }
    // A program Sval started, or Sval itself as it restarts, inherits the
    // name of a socket it does not have.
    unsetenv(SVAL_WINDOW_FD_ENV);
    unsetenv("MOZ_HEADLESS");
  }
  if (getenv(SVAL_WINDOW_MISSING_ENV)) {
    unsetenv(SVAL_WINDOW_MISSING_ENV);
    return;
  }
  const char* display = getenv("WAYLAND_DISPLAY");
  if (!display || !*display || getenv("MOZ_HEADLESS")) {
    return;
  }
  char socket[PATH_MAX];
  const char* folder = getenv("XDG_RUNTIME_DIR");
  snprintf(socket, sizeof(socket), "%s/%s",
           *display == '/' || !folder ? "" : folder, display);
  if (access(socket, F_OK) != 0) {
    return;
  }
  for (int i = 1; i < argc; i++) {
    const char* flag = argv[i];
    if (*flag != '-') {
      continue;
    }
    flag += flag[1] == '-' ? 2 : 1;
    for (const char* windowless :
         {"contentproc", "headless", "screenshot", "backgroundtask", "xpcshell",
          "app", "version", "v", "full-version", "help", "h", "?"}) {
      if (!strcasecmp(flag, windowless)) {
        return;
      }
    }
  }
  char self[PATH_MAX];
  const ssize_t length = readlink("/proc/self/exe", self, sizeof(self) - 1);
  if (length <= 0) {
    return;
  }
  self[length] = '\0';
  char program[PATH_MAX + 16];
  snprintf(program, sizeof(program), "%.*s/sval-window",
           int(strrchr(self, '/') - self), self);
  char** args = static_cast<char**>(calloc(size_t(argc) + 2, sizeof(char*)));
  if (!args) {
    return;
  }
  args[0] = program;
  args[1] = self;
  for (int i = 1; i < argc; i++) {
    args[i + 1] = argv[i];
  }
  execv(program, args);
  // Without sval-window, the windows are Gecko's own.
  free(args);
}

#endif
