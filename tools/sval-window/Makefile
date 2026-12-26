# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

# scripts/stage-sval-window.sh builds these two for a package, against the GTK
# in SYSROOT, the oldest the window runs on.
SYSROOT ?=
SVAL_BUILD_ID ?= dev
OUT ?= .

CFLAGS ?= -O2 -g
override CFLAGS += -std=gnu11 -D_GNU_SOURCE -Wall -Wextra -Wno-unused-parameter
ifneq ($(SYSROOT),)
# The architecture's own folders, which only Debian's compilers search.
ARCH_LIB := usr/lib/x86_64-linux-gnu
override CFLAGS += --sysroot=$(SYSROOT) \
  -isystem $(SYSROOT)/usr/include/x86_64-linux-gnu \
  -B$(SYSROOT)/$(ARCH_LIB) -L$(SYSROOT)/$(ARCH_LIB)
PKG_CONFIG := PKG_CONFIG_SYSROOT_DIR=$(SYSROOT) \
  PKG_CONFIG_LIBDIR=$(SYSROOT)/$(ARCH_LIB)/pkgconfig:$(SYSROOT)/usr/share/pkgconfig \
  pkg-config
else
PKG_CONFIG := pkg-config
endif

# The engine's half of the conversation shares the header.
PROTOCOL := ../../chrome/widget/gtk/SvalWindowProtocol.h
override CFLAGS += -I$(dir $(PROTOCOL))

# The Wayland protocols GTK leaves to the program, as Gecko keeps them.
WAYLAND ?= ../../build/firefox/widget/gtk/wayland
PROTOCOLS := $(addprefix $(WAYLAND)/,pointer-constraints-unstable-v1-protocol.c \
  relative-pointer-unstable-v1-protocol.c xdg-activation-v1-protocol.c)
LIBRARIES := gtk4 gtk4-unix-print wayland-client

all: $(OUT)/sval-window $(OUT)/libsval-window.so

$(OUT)/sval-window: main.c $(PROTOCOL)
	$(CC) $(CFLAGS) -o $@ main.c -ldl

$(OUT)/libsval-window.so: window.c $(PROTOCOL) $(PROTOCOLS)
	$(CC) $(CFLAGS) -fPIC -shared -fvisibility=hidden -Wl,--no-undefined \
	  -Wl,--allow-shlib-undefined -DSVAL_BUILD_ID='"$(SVAL_BUILD_ID)"' \
	  -I$(WAYLAND) $(shell $(PKG_CONFIG) --cflags $(LIBRARIES)) -o $@ \
	  window.c $(PROTOCOLS) \
	  $(shell $(PKG_CONFIG) --libs $(LIBRARIES)) -ldl -lm

$(OUT)/stand-in: stand-in.c $(PROTOCOL)
	$(CC) $(CFLAGS) $(shell $(PKG_CONFIG) --cflags gbm egl glesv2) -o $@ stand-in.c $(shell $(PKG_CONFIG) --libs gbm egl glesv2)

clean:
	rm -f $(OUT)/sval-window $(OUT)/libsval-window.so $(OUT)/stand-in

.PHONY: all clean
