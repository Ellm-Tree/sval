# 3530. A GTK 4 program opens Sval's windows on Linux

**Status:** Accepted on 2026-12-18.

## Context

Gecko's window code on Linux is written for GTK 3, and on Wayland it draws
into a surface of its own inside GTK's window. The window's frame and its
contents reach the desktop separately, so a window being resized shows the
two out of step, and lags. The same code holds years of workarounds for
desktops and drivers, and every one Sval patches is one to carry across
ESRs.

GTK 4 draws a window, its frame and a picture from the GPU as one commit.

## Decision

On Wayland, Sval's windows belong to `sval-window`, an ordinary GTK 4
program. It starts Gecko, which runs as it does with no display, draws on the
GPU and hands over each finished picture. The two processes talk over one
socket (`chrome/widget/gtk/SvalWindowProtocol.h`).

- **GTK does everything a window does:** moving, resizing, the frame, popups,
  keys, the input method, the clipboard, drags and the desktop's dialogs.
  Gecko is told what happened.
- **Gecko's own windows stay as the fallback** on X11, and where GTK 4.14 or
  the GL libraries GTK 4 needs are missing.
- **`sval-window` is compiled against GTK 4.14**, the oldest it runs on, and
  looks up what it uses of newer versions as it runs.
- **macOS and Windows keep Gecko's window code.**

Patching Gecko's window code is rejected: the frame and the contents stay
separate surfaces there, so each fix hides one case of the two being out of
step. Loading GTK 4 into Gecko's process is rejected too, because GTK 3 is
there already and the two can't share a process.

## Consequences

- What Firefox's window code handles for a desktop or a driver is Sval's to
  handle in `sval-window`, and Mozilla's fixes to that code reach only the
  fallback.
- Gecko counts itself as running with no display, so each place that asks is
  one to check when the ESR moves (`patches/gtk4-window.patch`).
- Each side has a test suite with a script in the other's place
  (`scripts/window-test.sh`), because Sval's other suites make their keys
  and clicks inside Gecko.
- The .deb and the .rpm recommend GTK 4, and the Arch package requires it.
