#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
#
# Give a Linux CI job's container a desktop for the suites: a display, a session
# bus, a window manager, a sound sink and XDG user directories. Run as root,
# after the tree is handed to the test user (scripts/as-test-user.sh).
#
# The display is a Wayland one, where Sval's windows are sval-window's, or with
# `x11` an X display on :99, where they are Gecko's own.
#
# sway is the Wayland desktop, with no screen. Mutter and others let a window
# come forward only after a click or a key, and the suites make theirs inside
# the browser; sway can be told to let any. It runs as the test user, whose
# programs alone can reach its socket. Its seat has a keyboard for as long as
# wtype holds one, as a desktop's does. scripts/test.sh prints its log
# (SVAL_TEST_DESKTOP_LOG) when Sval loses its connection to it.
#
# Everything started here outlives the step, because every step runs in the
# same container. Each step is its own shell, so the bus address reaches later
# steps through GITHUB_ENV. Xvfb and mutter run as root: they own the display,
# and the tests only need to connect to it.
#
# Xvfb runs with -noreset, as Mozilla's own test image starts it
# (taskcluster/docker/recipes/xvfb.sh). Without it the server resets each time
# its last client disconnects, and a client connecting during that reset is
# refused: the probe below disconnects just before mutter connects. Its log
# goes to /tmp/xvfb.log, printed when the desktop does not come up.
#
# The window manager activates each window as it maps, as a desktop does, so a
# dialog the browser opens takes the focus (the Dockerfile says why mutter). It
# is up once it has set _NET_SUPPORTING_WM_CHECK on the root window.
#
# The sound sink lets an audible tab become audible, and the XDG user
# directories let Gecko's BackupService resolve a Documents path on idle instead
# of throwing into whichever test is running.
#
# Toolkit's download tests open a download with an app named by its desktop
# id, org.gnome.gedit.desktop (test_launch_id in common_test_Download.js),
# and GIO makes a handler only for an id it finds a desktop entry for
# (nsGIOService::CreateHandlerAppFromAppId). The test never runs the app, so
# an entry whose command does nothing stands in for gedit.
#
# A desktop Linux has /etc/machine-id, which systemd writes at first boot and
# Sval reads to tell which computer a profile runs on. Debian's dbus package
# writes only /var/lib/dbus/machine-id and nothing in a container boots
# systemd, so the desktop writes it here as dbus-uuidgen does for D-Bus
# (machine-id(5)).
#
# Usage: ./scripts/start-test-desktop.sh wayland|x11
set -euo pipefail

desktop="${1:-}"
[[ "$desktop" == wayland || "$desktop" == x11 ]] || { echo "usage: $0 wayland|x11" >&2; exit 2; }
: "${GITHUB_ENV:?GITHUB_ENV is not set: this is for a CI job}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p /usr/share/applications
printf '[Desktop Entry]\nType=Application\nName=Text Editor\nExec=true %%U\nMimeType=text/plain;\n' \
  > /usr/share/applications/org.gnome.gedit.desktop

dbus-uuidgen --ensure=/etc/machine-id
test -s /etc/machine-id || { echo "no /etc/machine-id was written"; exit 1; }

start_x11() {
  export DISPLAY=:99
  Xvfb "$DISPLAY" -screen 0 1600x1200x24 -ac -noreset >/tmp/xvfb.log 2>&1 &
  for _ in $(seq 1 30); do
    xdpyinfo -display "$DISPLAY" >/dev/null 2>&1 && break
    sleep 1
  done
  xdpyinfo -display "$DISPLAY" >/dev/null 2>&1 || { echo "Xvfb never came up"; cat /tmp/xvfb.log; exit 1; }
  echo "DISPLAY=$DISPLAY" >> "$GITHUB_ENV"
}

wm_up() { xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | grep -q 'window id'; }
start_x11_windows() {
  mutter --x11 --replace --sm-disable >/tmp/mutter.log 2>&1 &
  for _ in $(seq 1 30); do
    wm_up && break
    sleep 1
  done
  wm_up || { echo "mutter never came up"; cat /tmp/mutter.log /tmp/xvfb.log; exit 1; }
}

start_wayland() {
  export XDG_RUNTIME_DIR=/tmp/wayland-desktop
  install -d -m 700 -o node -g node "$XDG_RUNTIME_DIR"
  cat > /tmp/sway.conf <<'CONFIG'
output HEADLESS-1 resolution 1600x1200
default_border none
xwayland disable
focus_follows_mouse no
focus_on_window_activation focus
for_window [app_id=".*"] floating enable
CONFIG
  WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman \
    "$REPO_ROOT/scripts/as-test-user.sh" sway -V -c /tmp/sway.conf >/tmp/sway.log 2>&1 &
  local socket=
  for _ in $(seq 1 30); do
    socket="$(find "$XDG_RUNTIME_DIR" -name 'wayland-*' -type s | head -1)"
    [[ -n "$socket" ]] && break
    sleep 1
  done
  [[ -n "$socket" ]] || { echo "sway never came up"; cat /tmp/sway.log; exit 1; }
  export WAYLAND_DISPLAY="${socket##*/}"
  # wtype counts microseconds in 32 bits, so one wait past 71 minutes ends
  # early. These come to 11 hours, longer than a job may run.
  local waits=()
  for _ in {1..10}; do waits+=(-s 4000000); done
  "$REPO_ROOT/scripts/as-test-user.sh" wtype "${waits[@]}" >/dev/null 2>&1 &
  # A login sets XDG_SESSION_TYPE, and WebRTC offers a page the screen on
  # Wayland only when it is set (DesktopCapturer::IsRunningUnderWayland).
  {
    echo "XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
    echo "WAYLAND_DISPLAY=$WAYLAND_DISPLAY"
    echo "XDG_SESSION_TYPE=wayland"
    echo "SVAL_TEST_DESKTOP_LOG=/tmp/sway.log"
  } >> "$GITHUB_ENV"
}

start_"$desktop"
bus="$(dbus-launch --sh-syntax | sed -n "s/^DBUS_SESSION_BUS_ADDRESS='\(.*\)';$/\1/p")"
[[ -n "$bus" ]] || { echo "dbus-launch gave no session bus address"; exit 1; }
export DBUS_SESSION_BUS_ADDRESS="$bus"
echo "DBUS_SESSION_BUS_ADDRESS=$bus" >> "$GITHUB_ENV"
[[ "$desktop" != x11 ]] || start_x11_windows

"$REPO_ROOT/scripts/as-test-user.sh" xdg-user-dirs-update
"$REPO_ROOT/scripts/as-test-user.sh" pulseaudio --daemonize --exit-idle-time=-1 \
  --load="module-null-sink sink_name=sval"
"$REPO_ROOT/scripts/as-test-user.sh" pactl info | head -2
