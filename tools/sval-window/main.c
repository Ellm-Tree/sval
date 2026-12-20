/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/* sval-window: Sval's windows, or where this system has no GTK 4 new enough
 * for them, Sval with Gecko's own. The windows are a library beside this
 * program, and loading it is what finds that out: it needs GTK 4.14. GTK in
 * turn ends a program whose system lacks these two of OpenGL's libraries, so
 * they are looked for first. */

#include <dlfcn.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include "SvalWindowProtocol.h"

int main(int argc, char** argv) {
  if (argc < 2) {
    fprintf(stderr, "usage: sval-window ENGINE [ARGUMENT...]\n");
    return 2;
  }
  char self[PATH_MAX], library[PATH_MAX + 32];
  const ssize_t length = readlink("/proc/self/exe", self, sizeof self - 1);
  if (length > 0) {
    self[length] = '\0';
    snprintf(library, sizeof library, "%.*s/libsval-window.so",
             (int)(strrchr(self, '/') - self), self);
    /* Every symbol now, for one that is missing later would end Sval, and for
     * all to see, for the library looks up what only newer GTKs have. */
    void* windows = dlopen(library, RTLD_NOW | RTLD_GLOBAL);
    int (*run)(int, char**) =
        windows ? (int (*)(int, char**))dlsym(windows, "sval_window_run")
                : NULL;
    if (run && dlopen("libEGL.so.1", RTLD_LAZY) &&
        dlopen("libGLESv2.so.2", RTLD_LAZY)) {
      return run(argc, argv);
    }
    const char* error = dlerror();
    fprintf(stderr, "sval-window: %s\n", error ? error : "no GTK");
  }
  setenv(SVAL_WINDOW_MISSING_ENV, "1", 1);
  execvp(argv[1], argv + 1);
  perror(argv[1]);
  return 127;
}
