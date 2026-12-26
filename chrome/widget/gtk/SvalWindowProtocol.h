/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/* What the window process and the engine say to each other, one message per
 * packet on a SOCK_SEQPACKET socket. A view is a window or a popup. */

#ifndef SVAL_WINDOW_PROTOCOL_H
#define SVAL_WINDOW_PROTOCOL_H

#include <errno.h>
#include <stdint.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

/* The engine's end of the socket, as a file descriptor number. */
#define SVAL_WINDOW_FD_ENV "SVAL_WINDOW_FD"

/* Set by sval-window when it has no GTK to open windows with. */
#define SVAL_WINDOW_MISSING_ENV "SVAL_WINDOW_MISSING"

/* The one pixel format in use, DRM_FORMAT_ARGB8888. */
#define FOURCC_ARGB8888 0x34325241u

enum {
  /* To the engine. */
  MSG_MODIFIER = 1, /* a buffer layout the window can show, one per message,
                       and fourcc 0 after the last */
  MSG_SIZE,         /* draw the window at width x height device pixels */
  MSG_STATE,        /* state is STATE_ bits */
  MSG_RELEASE,      /* the window is done with a buffer */
  MSG_MOTION,
  MSG_MOVED_BY, /* the mouse went dx, dy while MSG_LOCK_POINTER held the pointer
                   in place */
  MSG_LEAVE,
  MSG_BUTTON, /* code is the button, count the number of clicks */
  MSG_SCROLL, /* a wheel: dx and dy in its steps, or in logical pixels with
                 count 1 */
  MSG_PAN,    /* fingers on a touchpad: code is a GESTURE_, dx and dy logical
                 pixels */
  MSG_PINCH,  /* the same, with their spread in scale, 1 as they came down */
  MSG_TOUCH,  /* a finger on the screen: code is a GESTURE_, and count names
                 the finger until it ends */
  MSG_KEY,    /* code is the keyval, count the hardware code, text what it
                 types, key the rest */
  MSG_TEXT,    /* text the input method committed, attached when it is long */
  MSG_PREEDIT, /* the text it is composing, count the cursor's place in it. A
                  file is attached: a uint32_t that counts its clauses, each a
                  PreeditClause, and then the text. No file means no text. */
  MSG_CLOSE,   /* asks for the window to close */
  MSG_DISMISS, /* the desktop closed a popup */
  MSG_LOOK,    /* the desktop's look: state is LOOK_ bits, x the text scale,
                  y the font's size, and text its family and the icon theme,
                  a line each. Width, height and
                  count are the places of the minimize, maximize and close
                  buttons, or -1 for a button it leaves out. The rest is in
                  look. */
  MSG_SCREEN, /* the screen view is on, or for view 0 the one its first window
                 is likely on: width x height logical pixels at scale, count
                 refreshes a second */
  MSG_FRAME_CLOCK, /* the window in use starts to draw, at x on the monotonic
                      clock, and does so every y, both in microseconds */
  MSG_CLIPBOARD_OFFER, /* another application filled clipboard code; the file
                          attached lists its types, one to a line */
  MSG_CLIPBOARD_DATA,  /* answers read or token count, with the data attached as
                          a file if there is any */
  /* A drag over the view, at x, y, with MOD_ bits in state. Its data is
     CLIPBOARD_DRAG's. */
  MSG_DRAG_MOTION, /* code is the DRAG_ bits its source allows, and down is set
                      as it enters. Count is set when the drag is Sval's. */
  MSG_DRAG_LEAVE,
  MSG_DRAG_DROP, /* as MSG_DRAG_MOTION, and answered with MSG_DRAG_FINISH */
  MSG_DRAG_DONE, /* the drag Sval started is over: code is the DRAG_ bit that
                    was done with it, or 0, and down is set when the user
                    cancelled it */
  MSG_DIALOG_DONE, /* answers question count, with the answer attached as a
                      file, or none when the user closed the dialog */
  /* To the window. */
  MSG_FRAME = 100, /* a finished buffer, its file descriptor attached: one of
                      the GPU's, or with fourcc 0 a file in memory, whose
                      pixels are premultiplied B, G, R and A bytes. Down says
                      that only x, y, dx, dy, the last two its size, differs
                      from the picture before, in device pixels. */
  MSG_WINDOW,      /* make or size a window of width x height, named text as
                      in MSG_CLASS */
  MSG_POPUP,       /* show or move a popup over window parent, its outer
                      count pixels on every side the room for its shadow */
  MSG_HIDE,
  MSG_TITLE,
  MSG_CURSOR,  /* text is a CSS cursor name. A page's own picture may be
                  attached: RGBA, width x height pixels at scale, its hot
                  spot at x, y */
  MSG_MOVE,    /* the press last sent drags the window */
  MSG_MINIMUM, /* the smallest width x height */
  MSG_MAXIMIZE,
  MSG_FULLSCREEN,
  MSG_MINIMIZE,
  MSG_LOCK_POINTER, /* down holds the pointer where it is, until it is sent
                       with 0, and count asks for the mouse's own movement,
                       which the desktop speeds up otherwise */
  MSG_WINDOW_MENU, /* the desktop's own, where the last press was */
  MSG_INPUT_AREA, /* down turns the input method on, for text of
                     GtkInputPurpose code and GtkInputHints state, and count
                     asks for the keyboard on the screen */
  MSG_INPUT_PLACE, /* what the input method is asked to write is at x, y,
                      width, height */
  MSG_INPUT_RESET, /* the engine is done with what was being composed */
  MSG_KEEP_AWAKE, /* down keeps the screen on, until it is sent with 0 */
  MSG_TOKEN, /* asks, as read count, for the desktop's leave to bring another
                application forward */
  MSG_BLUR, /* down blurs what is behind x, y, width, height, with corners of
               radius scale. No width means the whole view. An outline may be
               attached in their place: rings filled even-odd, each a float
               that counts its points and a float x and y for each */
  MSG_OPAQUE, /* the parts of the window's pictures nothing shows through,
                 attached as OpaqueRects in device pixels, or no file for
                 none */
  MSG_CLIPBOARD_ADD,  /* data of type text for clipboard code, attached as a
                         file */
  MSG_CLIPBOARD_SET,  /* clipboard code takes what was added */
  MSG_CLIPBOARD_READ, /* asks, as read count, for the first of the types in
                         text, one to a line, that clipboard code has */
  MSG_CLASS, /* text is the window's name to the desktop */
  MSG_PRESENT, /* show the window, or raise it, with the desktop's leave for
                  that in text if another application passed it on. Down shows
                  it behind Sval's window in use, which keeps the keyboard. */
  MSG_DRAG_START, /* the press last sent drags what was added to
                     CLIPBOARD_DRAG, with the DRAG_ bits in code allowed. A
                     picture of width x height device pixels at scale is
                     attached, its hot spot at x, y, or parent is the popup
                     that is the picture. */
  MSG_DRAG_STATUS, /* code is the DRAG_ bit a drop here would do, or 0 */
  MSG_DRAG_FINISH, /* the drop was handled, as code says */
  MSG_ACCESSIBLE, /* screen readers find what the view shows at text, a
                     place on the accessibility bus as atk_plug_get_id
                     writes it */
  MSG_DIALOG, /* asks, as question count, with the DIALOG_ in code over the
                 view. Its fields are attached as a file that holds an a{sv}
                 GVariant, as the answer is. */
};

enum {
  STATE_ACTIVE = 1,
  STATE_MAXIMIZED = 2,
  STATE_FULLSCREEN = 4,
  STATE_TILED = 8,
  STATE_HIDDEN = 16, /* none of it can be seen */
};

enum {
  LOOK_DARK = 1,
  LOOK_MORE_CONTRAST = 2,
  LOOK_LESS_MOTION = 4,
  LOOK_BUTTONS_FIRST = 8, /* the window's buttons come before its contents */
  LOOK_OVERLAY_SCROLLBARS = 16,
  LOOK_BLUR = 32, /* the desktop can blur what is behind a window */
  LOOK_TOUCH = 64, /* there is a touchscreen */
};

enum {
  GESTURE_REST = 1, /* fingers lie still on a touchpad, and may scroll */
  GESTURE_BEGIN,
  GESTURE_MOVE,
  GESTURE_END,
  GESTURE_CANCEL,
};

/* The clipboards, as code. */
enum {
  CLIPBOARD_COPY = 0,
  CLIPBOARD_SELECTION = 1, /* what a middle click pastes */
  CLIPBOARD_DRAG = 2,
  CLIPBOARDS = 3,
};

enum {
  DIALOG_FILES = 1,
  DIALOG_COLOR,
  DIALOG_APP, /* which application opens a file */
  DIALOG_ALERT,
  DIALOG_PRINT,
};

/* What a drop does, as GDK and Gecko both number it. */
enum {
  DRAG_COPY = 1,
  DRAG_MOVE = 2,
  DRAG_LINK = 4,
};

enum {
  MOD_SHIFT = 1,
  MOD_CONTROL = 2,
  MOD_ALT = 4,
  MOD_SUPER = 8,
  MOD_CAPS_LOCK = 16,
  MOD_NUM_LOCK = 32,
  MOD_ALT_GRAPH = 64,
  MOD_SCROLL_LOCK = 128,
  /* Buttons held down before the event. */
  MOD_BUTTON1 = 256,
  MOD_BUTTON2 = 512,
  MOD_BUTTON3 = 1024,
};

/* Settings the desktop keeps for every application. -1 is one it leaves
 * open. */
typedef struct {
  int32_t blink_time, blink_timeout; /* ms a blink, s until it stops, or 0 */
  int32_t drag_threshold;
  int32_t double_click, middle_click; /* CLICK_, of a title bar */
  int32_t antialias, hinting;         /* 0 or 1 */
  int32_t hint_style; /* 0 for none to 3 for full */
  int32_t subpixel;   /* 0 for none, then rgb, bgr, vrgb and vbgr */
  int32_t font_weight;
  int32_t accent; /* 0xRRGGBB */
} LookInfo;

enum {
  CLICK_NOTHING,
  CLICK_MAXIMIZE,
  CLICK_MINIMIZE,
  CLICK_MENU,
};

/* A key in the layout in use, and in the first one that types Latin letters.
 * Characters are Unicode's, 0 for none. */
typedef struct {
  uint32_t own;               /* what it types with what is held */
  uint32_t plain, shifted;    /* what it types alone and with Shift */
  uint32_t latin, latin_shifted;
  uint32_t plain_keyval;
  uint32_t level;
  uint32_t flags; /* KEY_ bits */
} KeyInfo;

enum {
  KEY_REPEATS = 1,
  KEY_TAKEN = 2,    /* the input method took it */
  KEY_COMPOSES = 4, /* as part of a dead key or Compose sequence */
  KEY_HAS_LATIN = 8, /* the layout in use has no Latin letters, and another
                        does */
};

typedef struct {
  int32_t x, y, width, height;
} OpaqueRect;

/* Bytes start to end of the composed text. A color is 0xRRGGBB. */
typedef struct {
  uint32_t start, end;
  uint32_t underline; /* a PangoUnderline */
  uint32_t has;       /* CLAUSE_ bits for the colors it sets */
  uint32_t underline_color, foreground, background;
} PreeditClause;

enum {
  CLAUSE_UNDERLINE = 1,
  CLAUSE_FOREGROUND = 2,
  CLAUSE_BACKGROUND = 4,
};

typedef struct {
  uint32_t type;
  uint32_t view;
  uint32_t parent;
  /* Device pixels for MSG_SIZE and MSG_FRAME. Every other size and every
   * position is in logical pixels, a popup's from its window's corner. */
  int32_t width, height;
  double x, y, scale;
  double dx, dy;
  uint32_t code, state;
  uint32_t time; /* of input: the desktop's clock in ms, or 0 */
  int32_t count;
  int32_t down; /* pressed, or on */
  uint32_t buffer, fourcc, stride, offset;
  /* The whole buffer, whose first width x height pixels are the picture. */
  int32_t buffer_width, buffer_height;
  uint64_t modifier;
  KeyInfo key;
  LookInfo look;
  char text[256];
} Msg;

static inline int msg_send(int sock, const Msg* msg, int fd) {
  struct iovec iov;
  iov.iov_base = (void*)msg;
  iov.iov_len = sizeof *msg;
  union {
    struct cmsghdr align;
    char bytes[CMSG_SPACE(sizeof(int))];
  } control;
  memset(&control, 0, sizeof control);
  struct msghdr hdr;
  memset(&hdr, 0, sizeof hdr);
  hdr.msg_iov = &iov;
  hdr.msg_iovlen = 1;
  if (fd >= 0) {
    hdr.msg_control = control.bytes;
    hdr.msg_controllen = sizeof control;
    struct cmsghdr* c = CMSG_FIRSTHDR(&hdr);
    c->cmsg_level = SOL_SOCKET;
    c->cmsg_type = SCM_RIGHTS;
    c->cmsg_len = CMSG_LEN(sizeof(int));
    memcpy(CMSG_DATA(c), &fd, sizeof fd);
  }
  ssize_t n;
  do {
    n = sendmsg(sock, &hdr, MSG_NOSIGNAL);
  } while (n < 0 && errno == EINTR);
  return n == (ssize_t)sizeof *msg ? 0 : -1;
}

/* 1 for a message, 0 for none waiting, -1 when the other end is gone. */
static inline int msg_recv(int sock, Msg* msg, int* fd, int flags) {
  struct iovec iov;
  iov.iov_base = msg;
  iov.iov_len = sizeof *msg;
  union {
    struct cmsghdr align;
    char bytes[CMSG_SPACE(sizeof(int))];
  } control;
  struct msghdr hdr;
  memset(&hdr, 0, sizeof hdr);
  hdr.msg_iov = &iov;
  hdr.msg_iovlen = 1;
  hdr.msg_control = control.bytes;
  hdr.msg_controllen = sizeof control;
  ssize_t n;
  do {
    n = recvmsg(sock, &hdr, flags | MSG_CMSG_CLOEXEC);
  } while (n < 0 && errno == EINTR);
  *fd = -1;
  if (n < 0 && (errno == EAGAIN || errno == EWOULDBLOCK)) {
    return 0;
  }
  if (n != (ssize_t)sizeof *msg) {
    return -1;
  }
  struct cmsghdr* c = CMSG_FIRSTHDR(&hdr);
  if (c && c->cmsg_type == SCM_RIGHTS) {
    memcpy(fd, CMSG_DATA(c), sizeof *fd);
  }
  return 1;
}

#endif
