/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/* Sval's windows on Linux: an ordinary GTK 4 application whose content is
 * what the engine, in a process of its own, draws into graphics buffers. GTK
 * does everything a window does.
 *
 * This is libsval-window.so, which main.c loads. It calls nothing newer than
 * GTK 4.14 directly and looks up what it uses of newer ones. */

#include <dlfcn.h>
#include <fcntl.h>
#include <gdk/wayland/gdkwayland.h>
#include <glib-unix.h>
#include <gtk/a11y/gtkatspi.h>
#include <gtk/gtk.h>
#include <gtk/gtkunixprint.h>
#include <math.h>
#include <poll.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/wait.h>

#include "SvalWindowProtocol.h"
#include "pointer-constraints-unstable-v1-client-protocol.h"
#include "relative-pointer-unstable-v1-client-protocol.h"
#include "xdg-activation-v1-client-protocol.h"

/* The longest GTK's layout waits for the engine to draw a new size. Past it
 * the window shows the last picture, and the new one when it comes. */
#define FRAME_WAIT_MS 100

static int sock = -1;
static GtkApplication* app;
static gboolean show_stats;
static int waits, late;
static gint64 wait_total, wait_max;

/* ---- what Wayland has that GTK makes no use of */

static struct zwp_pointer_constraints_v1* constraints;
static struct zwp_relative_pointer_manager_v1* mice;
static struct xdg_activation_v1* activation;
static struct wl_seat* own_seat;
static struct wl_keyboard* own_keyboard;
/* Which of the windows has the keyboard, and since when. A window may close
 * before the desktop says it has lost it (find_focused). */
static struct wl_surface* focused_surface;
static uint32_t focused_serial;

static void on_keymap(void* data, struct wl_keyboard* k, uint32_t format,
                      int32_t fd, uint32_t size) {
  close(fd);
}

static void on_enter(void* data, struct wl_keyboard* k, uint32_t serial,
                     struct wl_surface* surface, struct wl_array* keys) {
  focused_surface = surface;
  focused_serial = serial;
}

static void on_keyboard_leave(void* data, struct wl_keyboard* k,
                              uint32_t serial, struct wl_surface* surface) {
  focused_surface = NULL;
}

static void on_own_key(void* data, struct wl_keyboard* k, uint32_t serial,
                       uint32_t time, uint32_t key, uint32_t state) {}

static void on_modifiers(void* data, struct wl_keyboard* k, uint32_t serial,
                         uint32_t down, uint32_t latched, uint32_t locked,
                         uint32_t group) {}

static void on_repeat_info(void* data, struct wl_keyboard* k, int32_t rate,
                           int32_t delay) {}

static void on_capabilities(void* data, struct wl_seat* seat, uint32_t has) {
  static const struct wl_keyboard_listener listener = {
      .keymap = on_keymap, .enter = on_enter, .leave = on_keyboard_leave,
      .key = on_own_key, .modifiers = on_modifiers,
      .repeat_info = on_repeat_info};
  if ((has & WL_SEAT_CAPABILITY_KEYBOARD) && !own_keyboard) {
    own_keyboard = wl_seat_get_keyboard(seat);
    wl_keyboard_add_listener(own_keyboard, &listener, NULL);
  } else if (!(has & WL_SEAT_CAPABILITY_KEYBOARD) && own_keyboard) {
    wl_keyboard_release(own_keyboard);
    own_keyboard = NULL;
    focused_surface = NULL;
  }
}

static void on_seat_name(void* data, struct wl_seat* seat, const char* name) {}

static void on_global(void* data, struct wl_registry* registry, uint32_t name,
                      const char* interface, uint32_t version) {
  if (g_str_equal(interface, zwp_pointer_constraints_v1_interface.name)) {
    constraints = wl_registry_bind(registry, name,
                                   &zwp_pointer_constraints_v1_interface, 1);
  } else if (g_str_equal(interface,
                         zwp_relative_pointer_manager_v1_interface.name)) {
    mice = wl_registry_bind(registry, name,
                            &zwp_relative_pointer_manager_v1_interface, 1);
  } else if (g_str_equal(interface, xdg_activation_v1_interface.name)) {
    activation =
        wl_registry_bind(registry, name, &xdg_activation_v1_interface, 1);
  } else if (g_str_equal(interface, wl_seat_interface.name) && !own_seat &&
             version >= 3) {
    /* The first version whose keyboard can be let go. */
    own_seat = wl_registry_bind(registry, name, &wl_seat_interface, 3);
  }
}

static void on_global_gone(void* data, struct wl_registry* registry,
                           uint32_t name) {}

/* A queue of its own keeps the wait from handling GTK's events. What is bound
 * moves to GTK's queue, where its events are then handled. */
static void find_protocols(struct wl_display* display) {
  static const struct wl_registry_listener listener = {
      .global = on_global, .global_remove = on_global_gone};
  static const struct wl_seat_listener seat_listener = {
      .capabilities = on_capabilities, .name = on_seat_name};
  struct wl_event_queue* queue = wl_display_create_queue(display);
  struct wl_display* wrapper = wl_proxy_create_wrapper(display);
  wl_proxy_set_queue((struct wl_proxy*)wrapper, queue);
  struct wl_registry* registry = wl_display_get_registry(wrapper);
  wl_proxy_wrapper_destroy(wrapper);
  wl_registry_add_listener(registry, &listener, NULL);
  if (wl_display_roundtrip_queue(display, queue) >= 0) {
    void* const found[] = {constraints, mice, activation, own_seat};
    for (guint i = 0; i < G_N_ELEMENTS(found); i++) {
      if (found[i]) {
        wl_proxy_set_queue(found[i], NULL);
      }
    }
    if (own_seat) {
      wl_seat_add_listener(own_seat, &seat_listener, NULL);
    }
  }
  wl_registry_destroy(registry);
  wl_event_queue_destroy(queue);
}

/* The desktop lets an application in use bring a window forward, its own or
 * another's. GTK proves that it is by the last click or key alone, and a page
 * or a menu may act long after one, so this shows who has the keyboard. */
typedef void (*TokenUse)(const char* token, uint32_t id);
typedef struct {
  TokenUse use;
  uint32_t id;
} TokenWait;

static void on_token(void* data, struct xdg_activation_token_v1* token,
                     const char* text) {
  g_autofree TokenWait* wait = data;
  wait->use(text, wait->id);
  xdg_activation_token_v1_destroy(token);
}

/* The surface with the keyboard, if it is still an open window's. */
static struct wl_surface* find_focused(void) {
  GListModel* windows = gtk_window_get_toplevels();
  for (guint i = 0; i < g_list_model_get_n_items(windows); i++) {
    g_autoptr(GtkNative) window = g_list_model_get_item(windows, i);
    GdkSurface* surface = gtk_native_get_surface(window);
    if (surface && focused_surface &&
        gdk_wayland_surface_get_wl_surface(surface) == focused_surface) {
      return focused_surface;
    }
  }
  return NULL;
}

/* False when none of the windows has the keyboard. */
static gboolean ask_for_token(TokenUse use, uint32_t id) {
  static const struct xdg_activation_token_v1_listener listener = {
      .done = on_token};
  struct wl_surface* focused = find_focused();
  if (!activation || !own_seat || !focused) {
    return FALSE;
  }
  TokenWait* wait = g_new(TokenWait, 1);
  *wait = (TokenWait){.use = use, .id = id};
  struct xdg_activation_token_v1* token =
      xdg_activation_v1_get_activation_token(activation);
  xdg_activation_token_v1_add_listener(token, &listener, wait);
  xdg_activation_token_v1_set_serial(token, focused_serial, own_seat);
  xdg_activation_token_v1_set_surface(token, focused);
  xdg_activation_token_v1_commit(token);
  return TRUE;
}

/* ---- the view: a widget that shows the engine's latest buffer */

#define SVAL_TYPE_VIEW (sval_view_get_type())
G_DECLARE_FINAL_TYPE(SvalView, sval_view, SVAL, VIEW, GtkWidget)

struct _SvalView {
  GtkWidget parent;
  uint32_t id;
  GtkWidget* holder; /* the window or popover the view fills */
  gboolean popup;
  GdkTexture* texture; /* the whole buffer, the picture in its first corner */
  int width, height;   /* the picture */
  gboolean missed;     /* a picture after it could not be shown */
  int want_width, want_height; /* the size last asked of the engine */
  int asked_width, asked_height, asks; /* and by the engine (check_size) */
  guint size_check;
  double scale;
  double x, y; /* the pointer's last place */
  uint32_t sent_state;
  /* The press that may drag the window. */
  gboolean press_moves;
  double press_x, press_y;
  guint32 press_time;
  int press_button; /* 0 for a finger */
  gboolean panning;
  GHashTable* fingers; /* GdkEventSequence -> the engine's name for it */
  GdkDevice* press_device;
  GdkEvent* press_event;
  GdkMonitor* monitor;
  uint32_t buttons; /* MOD_BUTTON bits the engine knows as held */
  guint clicked;    /* the button pressed last, and how often in a row */
  int clicks;
  /* Whether the desktop blurs what is behind the view, and the part of the
   * view it does so behind: all of it, or a popup's own outline. */
  gboolean blur;
  GskRenderNode* blur_node; /* what asks for it, at blur_width, blur_height */
  int blur_width, blur_height;
  GskRoundedRect blur_area;
  GskPath* blur_outline; /* in place of the area, for a popup that has one */
  /* The parts of the picture nothing shows through, in device pixels. */
  cairo_region_t* opaque;
  /* What the engine last named, until a picture that has it is here
   * (take_opaque). */
  cairo_region_t* opaque_next;
  int opaque_frames;
  guint opaque_timer;
  cairo_region_t* opaque_told; /* what the desktop has of them */
  /* What hands a window's picture to the desktop, a GtkGraphicsOffload, and
   * how much of the view it covers, in logical pixels. */
  GtkWidget *direct, *direct_holder;
  int direct_width, direct_height;
  guint draws;
  /* While its edge is dragged a blurred window is drawn solid, and fades back
   * after (resize_solid). */
  gboolean dragged;
  double solid; /* 1 for solid, 0 for as see-through as the engine drew it */
  GdkTexture* tint; /* one pixel of the window's color */
  gint64 sized_at, fade_from;
  guint still_timer, fade;
  /* What a drop would do, and whether it was made. */
  uint32_t drop_action;
  gboolean dropped;
  char* class_name;
  GtkAccessible* accessible; /* a GtkAtSpiSocket */
  /* The input method, and what it made of the key in hand. */
  GtkIMContext* im;
  gboolean im_on, in_key, im_resets, focused;
  gboolean in_sequence; /* of a dead key or Compose */
  gboolean alt_graph;
  guint key_down; /* the last key pressed, until it is let go */
  /* While a page holds the pointer. */
  struct zwp_locked_pointer_v1* locked;
  struct zwp_relative_pointer_v1* mouse;
  gboolean unaccelerated;
  GPtrArray* held; /* HeldText */
};

/* What the view shows is the engine's, and so are its words for screen
 * readers, which GTK reaches through a socket as the view's one child. */
static GtkAccessible* first_accessible(GtkAccessible* accessible) {
  SvalView* self = (SvalView*)accessible;
  return self->accessible ? g_object_ref(self->accessible) : NULL;
}

static void accessible_init(GtkAccessibleInterface* iface) {
  iface->get_first_accessible_child = first_accessible;
}

G_DEFINE_FINAL_TYPE_WITH_CODE(SvalView, sval_view, GTK_TYPE_WIDGET,
                              G_IMPLEMENT_INTERFACE(GTK_TYPE_ACCESSIBLE,
                                                    accessible_init))

static GHashTable* views; /* id -> SvalView */

static SvalView* find_view(uint32_t id) {
  return g_hash_table_lookup(views, GUINT_TO_POINTER(id));
}

static void send_simple(uint32_t type, SvalView* self) {
  Msg m = {.type = type, .view = self->id};
  msg_send(sock, &m, -1);
}

typedef struct {
  uint32_t view, buffer;
  int fd;
  void* data; /* the file's, for one in memory */
  gsize size;
} Held;

static void buffer_released(gpointer data) {
  Held* held = data;
  Msg m = {.type = MSG_RELEASE, .view = held->view, .buffer = held->buffer};
  msg_send(sock, &m, -1);
  close(held->fd);
  g_free(held);
}

static GdkTexture* gpu_texture(SvalView* view, const Msg* m, Held* held,
                               gboolean follows, GError** error) {
  g_autoptr(GdkDmabufTextureBuilder) b = gdk_dmabuf_texture_builder_new();
  gdk_dmabuf_texture_builder_set_display(
      b, gtk_widget_get_display(GTK_WIDGET(view)));
  /* Some drivers, NVIDIA's for one, lay a buffer out by this size and not by
   * its stride, so it is never the picture's where the two differ. */
  gdk_dmabuf_texture_builder_set_width(b, m->buffer_width);
  gdk_dmabuf_texture_builder_set_height(b, m->buffer_height);
  gdk_dmabuf_texture_builder_set_fourcc(b, m->fourcc);
  gdk_dmabuf_texture_builder_set_modifier(b, m->modifier);
  gdk_dmabuf_texture_builder_set_premultiplied(b, TRUE);
  gdk_dmabuf_texture_builder_set_n_planes(b, 1);
  gdk_dmabuf_texture_builder_set_fd(b, 0, held->fd);
  gdk_dmabuf_texture_builder_set_stride(b, 0, m->stride);
  gdk_dmabuf_texture_builder_set_offset(b, 0, m->offset);
  if (follows) {
    cairo_region_t* changed = cairo_region_create_rectangle(
        &(cairo_rectangle_int_t){(int)m->x, (int)m->y, (int)m->dx,
                                 (int)m->dy});
    gdk_dmabuf_texture_builder_set_update_texture(b, view->texture);
    gdk_dmabuf_texture_builder_set_update_region(b, changed);
    cairo_region_destroy(changed);
  }
  return gdk_dmabuf_texture_builder_build(b, buffer_released, held, error);
}

static void memory_released(gpointer data) {
  Held* held = data;
  munmap(held->data, held->size);
  buffer_released(held);
}

/* A picture drawn without the GPU. */
static GdkTexture* memory_texture(const Msg* m, Held* held, GError** error) {
  held->size = (gsize)m->stride * m->height;
  held->data = mmap(NULL, held->size, PROT_READ, MAP_SHARED, held->fd, 0);
  if (held->data == MAP_FAILED) {
    g_set_error_literal(error, G_IO_ERROR, g_io_error_from_errno(errno),
                        g_strerror(errno));
    return NULL;
  }
  g_autoptr(GBytes) bytes = g_bytes_new_with_free_func(
      held->data, held->size, memory_released, held);
  return gdk_memory_texture_new(m->width, m->height,
                                GDK_MEMORY_B8G8R8A8_PREMULTIPLIED, bytes,
                                m->stride);
}

/* The engine draws at most two pictures at a time
 * (RenderThread::TooManyPendingFrames), so the third after it names the opaque
 * parts was laid out with them. */
#define OPAQUE_FRAMES 3
/* A window that stops drawing sooner has its last picture by then, in ms. */
#define OPAQUE_WAIT 250

static gboolean show_opaque(gpointer data) {
  SvalView* view = data;
  g_clear_handle_id(&view->opaque_timer, g_source_remove);
  g_clear_pointer(&view->opaque, cairo_region_destroy);
  view->opaque = g_steal_pointer(&view->opaque_next);
  g_clear_pointer(&view->blur_node, gsk_render_node_unref);
  gtk_widget_queue_draw(GTK_WIDGET(view));
  return G_SOURCE_REMOVE;
}

static void wait_for_opaque(SvalView* view) {
  g_clear_handle_id(&view->opaque_timer, g_source_remove);
  view->opaque_timer = g_timeout_add(OPAQUE_WAIT, show_opaque, view);
}

static void take_frame(const Msg* m, int fd) {
  SvalView* view = find_view(m->view);
  Held* held = g_new(Held, 1);
  *held = (Held){.view = m->view, .buffer = m->buffer, .fd = fd};
  if (!view) {
    buffer_released(held);
    return;
  }
  g_autoptr(GError) error = NULL;
  const gboolean follows =
      m->down && view->texture && !view->missed && view->width == m->width &&
      view->height == m->height &&
      gdk_texture_get_width(view->texture) == m->buffer_width &&
      gdk_texture_get_height(view->texture) == m->buffer_height;
  g_autoptr(GdkTexture) texture =
      m->fourcc ? gpu_texture(view, m, held, follows, &error)
                : memory_texture(m, held, &error);
  if (!texture) {
    g_printerr("buffer refused: %s\n", error->message);
    buffer_released(held);
    view->missed = TRUE;
    return;
  }
  view->missed = FALSE;
  g_set_object(&view->texture, texture);
  view->width = m->width;
  view->height = m->height;
  gtk_widget_queue_draw(GTK_WIDGET(view));
  if (view->direct) {
    gtk_widget_queue_draw(view->direct);
  }
  if (view->opaque_next) {
    if (--view->opaque_frames > 0) {
      wait_for_opaque(view);
    } else {
      show_opaque(view);
    }
  }
}

static void handle(const Msg* m, int fd);

/* Messages that change widgets, set aside while a layout waits for a frame. */
typedef struct {
  Msg msg;
  int fd;
} SetAside;
static GQueue set_aside = G_QUEUE_INIT;

static void handle_set_aside(void) {
  SetAside* s;
  while ((s = g_queue_pop_head(&set_aside))) {
    handle(&s->msg, s->fd);
    g_free(s);
  }
}

static gboolean idle_set_aside(gpointer data) {
  handle_set_aside();
  return G_SOURCE_REMOVE;
}

static gboolean shows_wanted_size(SvalView* self) {
  return self->texture && self->width == self->want_width &&
         self->height == self->want_height;
}

/* GTK answers the compositor's size with the contents this layout leads to.
 * Waiting here for the engine's picture at that size puts the window, its
 * frame and the page in one commit. */
static void wait_for_frame(SvalView* self) {
  const gint64 start = g_get_monotonic_time();
  const gint64 deadline = start + FRAME_WAIT_MS * 1000;
  while (!shows_wanted_size(self)) {
    const gint64 left = deadline - g_get_monotonic_time();
    struct pollfd p = {sock, POLLIN, 0};
    if (left <= 0 || poll(&p, 1, (int)(left / 1000) + 1) <= 0) {
      late++;
      break;
    }
    Msg m;
    int fd;
    const int r = msg_recv(sock, &m, &fd, MSG_DONTWAIT);
    if (r < 0) {
      break;
    }
    if (r == 0) {
      continue;
    }
    if (m.type == MSG_FRAME) {
      take_frame(&m, fd);
    } else {
      if (g_queue_is_empty(&set_aside)) {
        g_idle_add(idle_set_aside, NULL);
      }
      SetAside* s = g_new(SetAside, 1);
      *s = (SetAside){m, fd};
      g_queue_push_tail(&set_aside, s);
    }
  }
  const gint64 took = g_get_monotonic_time() - start;
  waits++;
  wait_total += took;
  wait_max = MAX(wait_max, took);
  if (show_stats && waits % 25 == 0) {
    g_printerr("sizes %d, waited %.1f ms on average, %.1f ms at most, %d late\n",
               waits, wait_total / 1000.0 / waits, wait_max / 1000.0, late);
  }
}

static void place_popovers(SvalView* self) {
  for (GtkWidget* child = gtk_widget_get_first_child(GTK_WIDGET(self)); child;
       child = gtk_widget_get_next_sibling(child)) {
    if (GTK_IS_POPOVER(child)) {
      gtk_popover_present(GTK_POPOVER(child));
    }
  }
}

/* ---- a solid window while its edge is dragged
 *
 * The desktop blurs what is behind the window again at every size, which takes
 * the GPU time the window needs. GNOME's blur also flickers then: it skips
 * pixels of what it blurs, and which ones changes with the size. */

/* Size changes closer together than this are a drag, and a maximized or tiled
 * window's single one is not. */
#define DRAG_STEP_US (100 * 1000)
/* GTK does not say when a drag ends. The pointer comes back to the window
 * then, unless it was let go outside. Hyprland reports the pointer all through
 * a drag, so it counts once the size has been still for a moment. */
#define DRAG_STILL_MS 600
#define POINTER_BACK_US (150 * 1000)
#define FADE_US (200 * 1000)

/* The window's color is the engine's to choose, so it is read from the picture,
 * at the left edge, which is the window's own whatever page is open. */
#define TINT_X 4

static void take_tint(SvalView* self) {
  GskRenderer* renderer =
      gtk_native_get_renderer(gtk_widget_get_native(GTK_WIDGET(self)));
  g_autoptr(GskRenderNode) picture = gsk_texture_node_new(
      self->texture,
      &GRAPHENE_RECT_INIT(0, 0, gdk_texture_get_width(self->texture),
                          gdk_texture_get_height(self->texture)));
  /* The color as it is before it lets anything through. */
  graphene_matrix_t matrix;
  graphene_vec4_t offset;
  graphene_matrix_init_from_float(
      &matrix,
      (const float[]){1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0});
  graphene_vec4_init(&offset, 0, 0, 0, 1);
  g_autoptr(GskRenderNode) color =
      gsk_color_matrix_node_new(picture, &matrix, &offset);
  g_clear_object(&self->tint);
  self->tint = gsk_renderer_render_texture(
      renderer, color,
      &GRAPHENE_RECT_INIT((int)(TINT_X * self->scale), self->height / 2, 1, 1));
}

static gboolean fade_step(GtkWidget* widget, GdkFrameClock* clock,
                          gpointer data) {
  SvalView* self = SVAL_VIEW(widget);
  const gint64 now = gdk_frame_clock_get_frame_time(clock);
  if (!self->fade_from) {
    self->fade_from = now;
  }
  gboolean animations;
  g_object_get(gtk_widget_get_settings(widget), "gtk-enable-animations",
               &animations, NULL);
  self->solid =
      animations ? MAX(0, 1 - (now - self->fade_from) / (double)FADE_US) : 0;
  gtk_widget_queue_draw(widget);
  if (self->solid > 0) {
    return G_SOURCE_CONTINUE;
  }
  self->fade = 0;
  return G_SOURCE_REMOVE;
}

static void drag_ended(SvalView* self) {
  if (!self->dragged) {
    return;
  }
  self->dragged = FALSE;
  g_clear_handle_id(&self->still_timer, g_source_remove);
  self->fade_from = 0;
  self->fade = gtk_widget_add_tick_callback(GTK_WIDGET(self), fade_step, NULL,
                                            NULL);
}

static void on_pointer_back(SvalView* self) {
  if (g_get_monotonic_time() - self->sized_at > POINTER_BACK_US) {
    drag_ended(self);
  }
}

static gboolean on_still(gpointer data) {
  SvalView* self = data;
  self->still_timer = 0;
  drag_ended(self);
  return G_SOURCE_REMOVE;
}

static void resize_solid(SvalView* self) {
  const gint64 now = g_get_monotonic_time();
  const gboolean drag = now - self->sized_at < DRAG_STEP_US;
  self->sized_at = now;
  if (!self->blur || !(drag || self->dragged)) {
    return;
  }
  if (!self->dragged) {
    take_tint(self);
  }
  self->dragged = TRUE;
  self->solid = 1;
  if (self->fade) {
    gtk_widget_remove_tick_callback(GTK_WIDGET(self), self->fade);
    self->fade = 0;
  }
  g_clear_handle_id(&self->still_timer, g_source_remove);
  self->still_timer = g_timeout_add(DRAG_STILL_MS, on_still, self);
}

/* The desktop takes a picture only at whole pixels, its own and logical ones,
 * so this is the most of a length that ends on both. Scales are whole numbers
 * of 120ths. */
static int whole_pixels(int length, double scale) {
  for (int n = length; n > 0 && n > length - 120; n--) {
    if (fabs(n * scale - round(n * scale)) < 1e-3) {
      return n;
    }
  }
  return 0;
}

static void use_direct(SvalView* view, gboolean use);

static void sval_view_size_allocate(GtkWidget* widget, int width, int height,
                                    int baseline) {
  SvalView* self = SVAL_VIEW(widget);
  GtkNative* native = gtk_widget_get_native(widget);
  GdkSurface* surface = native ? gtk_native_get_surface(native) : NULL;
  if (self->popup) {
    return; /* The engine gives a popup its size, at its window's scale. */
  }
  self->scale = surface ? gdk_surface_get_scale(surface) : 1.0;
  place_popovers(self);
  /* GDK may put a region of its own in place as the window is laid out. */
  g_clear_pointer(&self->opaque_told, cairo_region_destroy);
  self->direct_width = whole_pixels(width, self->scale);
  self->direct_height = whole_pixels(height, self->scale);
  gtk_widget_measure(self->direct_holder, GTK_ORIENTATION_HORIZONTAL, -1, NULL,
                     NULL, NULL, NULL);
  gtk_widget_size_allocate(self->direct_holder,
                           &(GtkAllocation){0, 0, width, height}, -1);
  const int w = MAX(1, (int)(width * self->scale + 0.5));
  const int h = MAX(1, (int)(height * self->scale + 0.5));
  if (w == self->want_width && h == self->want_height) {
    return;
  }
  const gboolean first = !self->texture;
  self->want_width = w;
  self->want_height = h;
  use_direct(self, TRUE);
  Msg m = {.type = MSG_SIZE, .view = self->id, .width = w, .height = h,
           .scale = self->scale};
  msg_send(sock, &m, -1);
  if (!first) {
    resize_solid(self);
    wait_for_frame(self);
  }
}

/* GTK has the desktop blur what is behind a blur of the window's own
 * background, when the blur's radius, before any scaling, is at least 20
 * (gsk_render_node_compute_background_blur). It draws that blur as well, of a
 * background that is empty here, so the blur is scaled down to almost
 * nothing. The desktop picks its own radius. */
static void (*push_copy)(GtkSnapshot*);
static void (*append_paste)(GtkSnapshot*, const graphene_rect_t*, gsize);

typedef cairo_region_t Region;
G_DEFINE_AUTOPTR_CLEANUP_FUNC(Region, cairo_region_destroy)

/* The window's own corners are GTK's to round, in the css below. */
#define CORNER 15

/* The parts nothing shows through in logical pixels, each rounded inward, of
 * the picture shown. NULL for none. */
static cairo_region_t* opaque_parts(SvalView* self) {
  if (!self->opaque || !self->texture) {
    return NULL;
  }
  g_autoptr(Region) shown = cairo_region_copy(self->opaque);
  cairo_region_intersect_rectangle(
      shown, &(cairo_rectangle_int_t){0, 0, self->width, self->height});
  cairo_region_t* parts = cairo_region_create();
  for (int n = 0; n < cairo_region_num_rectangles(shown); n++) {
    cairo_rectangle_int_t r;
    cairo_region_get_rectangle(shown, n, &r);
    const int x = (int)ceil(r.x / self->scale);
    const int y = (int)ceil(r.y / self->scale);
    const int right = (int)floor((r.x + r.width) / self->scale);
    const int bottom = (int)floor((r.y + r.height) / self->scale);
    if (right > x && bottom > y) {
      cairo_region_union_rectangle(
          parts, &(cairo_rectangle_int_t){x, y, right - x, bottom - y});
    }
  }
  return parts;
}

/* The desktop then draws nothing under those parts, which it otherwise does
 * for every picture: what is behind the window, and the blur of it. GDK loses
 * a change that comes with a picture handed over (gdk_wayland_subsurface_attach
 * clears opaque_region_dirty), and the desktop would leave out what shows
 * through, so it is told here. GTK's next commit carries it. */
static void set_opaque(SvalView* self) {
  GtkNative* native = gtk_widget_get_native(GTK_WIDGET(self));
  graphene_point_t place;
  double left, top;
  if (self->popup ||
      !gtk_widget_compute_point(GTK_WIDGET(self), GTK_WIDGET(native),
                                &GRAPHENE_POINT_INIT(0, 0), &place)) {
    return;
  }
  gtk_native_get_surface_transform(native, &left, &top);
  g_autoptr(Region) parts = opaque_parts(self);
  if (parts && left > 0) {
    /* A shadow around the window means round corners too. */
    const int right = gtk_widget_get_width(GTK_WIDGET(self)) - CORNER;
    const int bottom = gtk_widget_get_height(GTK_WIDGET(self)) - CORNER;
    for (int n = 0; n < 4; n++) {
      cairo_region_subtract_rectangle(
          parts, &(cairo_rectangle_int_t){n & 1 ? right : 0,
                                          n & 2 ? bottom : 0, CORNER, CORNER});
    }
  }
  if (parts) {
    cairo_region_translate(parts, (int)(left + place.x), (int)(top + place.y));
  }
  GdkSurface* surface = gtk_native_get_surface(native);
  if (!GDK_IS_WAYLAND_SURFACE(surface) ||
      (self->opaque_told && parts &&
       cairo_region_equal(self->opaque_told, parts))) {
    return;
  }
  g_clear_pointer(&self->opaque_told, cairo_region_destroy);
  self->opaque_told = parts ? cairo_region_copy(parts) : NULL;
  struct wl_region* region =
      wl_compositor_create_region(gdk_wayland_display_get_wl_compositor(
          gtk_widget_get_display(GTK_WIDGET(self))));
  for (int n = 0; parts && n < cairo_region_num_rectangles(parts); n++) {
    cairo_rectangle_int_t r;
    cairo_region_get_rectangle(parts, n, &r);
    wl_region_add(region, r.x, r.y, r.width, r.height);
  }
  wl_surface_set_opaque_region(gdk_wayland_surface_get_wl_surface(surface),
                               region);
  wl_region_destroy(region);
}

/* The view but for its opaque parts, or NULL when it has none. */
static GskPath* blur_around(SvalView* self, const graphene_rect_t* whole) {
  g_autoptr(Region) parts = self->popup ? NULL : opaque_parts(self);
  if (!parts || cairo_region_is_empty(parts)) {
    return NULL;
  }
  g_autoptr(GskPathBuilder) path = gsk_path_builder_new();
  gsk_path_builder_add_rect(path, whole);
  for (int n = 0; n < cairo_region_num_rectangles(parts); n++) {
    cairo_rectangle_int_t r;
    cairo_region_get_rectangle(parts, n, &r);
    gsk_path_builder_add_rect(
        path, &GRAPHENE_RECT_INIT(r.x, r.y, r.width, r.height));
  }
  return gsk_path_builder_to_path(path);
}

static void ask_for_blur(SvalView* self, GtkSnapshot* snapshot) {
  const float shrink = 1.0f / 256;
  GskRoundedRect area = self->blur_area;
  if (area.bounds.size.width <= 0) {
    gsk_rounded_rect_init_from_rect(
        &area,
        &GRAPHENE_RECT_INIT(0, 0, gtk_widget_get_width(GTK_WIDGET(self)),
                            gtk_widget_get_height(GTK_WIDGET(self))),
        0);
  }
  graphene_rect_t grown;
  graphene_rect_scale(&area.bounds, 1 / shrink, 1 / shrink, &grown);
  /* Built apart, for a snapshot would multiply the radius by the scale. */
  GtkSnapshot* apart = gtk_snapshot_new();
  gtk_snapshot_push_blur(apart, 20);
  append_paste(apart, &grown, 0);
  gtk_snapshot_pop(apart);
  g_autoptr(GskRenderNode) blur = gtk_snapshot_free_to_node(apart);
  g_autoptr(GskTransform) scale = gsk_transform_scale(NULL, shrink, shrink);
  g_autoptr(GskRenderNode) shrunk = gsk_transform_node_new(blur, scale);
  g_autoptr(GskPath) around = blur_around(self, &area.bounds);
  push_copy(snapshot);
  if (around) {
    gtk_snapshot_push_fill(snapshot, around, GSK_FILL_RULE_EVEN_ODD);
  } else if (self->blur_outline) {
    gtk_snapshot_push_fill(snapshot, self->blur_outline,
                           GSK_FILL_RULE_EVEN_ODD);
  } else {
    gtk_snapshot_push_rounded_clip(snapshot, &area);
  }
  gtk_snapshot_append_node(snapshot, shrunk);
  gtk_snapshot_pop(snapshot);
  gtk_snapshot_pop(snapshot);
}

static void append_part(SvalView* self, GtkSnapshot* snapshot, float x,
                        float y, float width, float height) {
  if (width <= 0 || height <= 0) {
    return;
  }
  gtk_snapshot_push_clip(snapshot, &GRAPHENE_RECT_INIT(x, y, width, height));
  gtk_snapshot_append_texture(
      snapshot, self->texture,
      &GRAPHENE_RECT_INIT(0, 0,
                          gdk_texture_get_width(self->texture) / self->scale,
                          gdk_texture_get_height(self->texture) / self->scale));
  gtk_snapshot_pop(snapshot);
}

/* The window's picture. GTK hands it to the desktop as it is, where it can,
 * and otherwise draws it like any other. A slow GPU has no time to copy a
 * whole window for each picture of a scroll. It never moves within the
 * window: Hyprland has shown one that did with its new picture in the old
 * place. */
#define SVAL_TYPE_DIRECT (sval_direct_get_type())
G_DECLARE_FINAL_TYPE(SvalDirect, sval_direct, SVAL, DIRECT, GtkWidget)
struct _SvalDirect {
  GtkWidget parent;
  SvalView* view; /* which holds it */
};
G_DEFINE_FINAL_TYPE(SvalDirect, sval_direct, GTK_TYPE_WIDGET)

static void sval_direct_snapshot(GtkWidget* widget, GtkSnapshot* snapshot) {
  SvalView* view = SVAL_DIRECT(widget)->view;
  if (view->texture) {
    /* A late picture keeps its own size. */
    append_part(view, snapshot, 0, 0,
                MIN(view->direct_width, view->width / view->scale),
                MIN(view->direct_height, view->height / view->scale));
  }
}

static void sval_direct_class_init(SvalDirectClass* klass) {
  GTK_WIDGET_CLASS(klass)->snapshot = sval_direct_snapshot;
}

static void sval_direct_init(SvalDirect* self) {}

static void add_direct(SvalView* view) {
  view->direct = g_object_new(SVAL_TYPE_DIRECT, NULL);
  SVAL_DIRECT(view->direct)->view = view;
  view->direct_holder = gtk_graphics_offload_new(view->direct);
  gtk_widget_set_can_target(view->direct_holder, FALSE);
  gtk_widget_set_parent(view->direct_holder, GTK_WIDGET(view));
}

static void use_direct(SvalView* view, gboolean use) {
  if (view->direct_holder) {
    gtk_graphics_offload_set_enabled(
        GTK_GRAPHICS_OFFLOAD(view->direct_holder),
        use ? GTK_GRAPHICS_OFFLOAD_ENABLED : GTK_GRAPHICS_OFFLOAD_DISABLED);
  }
}

/* How many requests may wait on the desktop, and how many draws go between two
 * looks at them. */
#define WAITING_MOST 1000
#define WAITING_LOOK 64

/* With each draw GDK asks the desktop when the picture it hands over shows
 * (gdk_wayland_subsurface_request_frame), and asks again though it has no
 * answer. While GTK draws the picture itself, as it does one from memory, none
 * comes. The desktop answers them all as the window closes, and ends Sval's
 * connection where so many overflow it, so a window whose requests pile up
 * stops handing its picture over, which it was not doing, until its size
 * changes. libwayland reuses the numbers of objects that are gone before it
 * takes a higher one, so a number this high means as many are left. */
static void check_waiting(SvalView* self) {
  static guint32 most = WAITING_MOST;
  if (!self->direct_holder || ++self->draws % WAITING_LOOK) {
    return;
  }
  struct wl_region* object =
      wl_compositor_create_region(gdk_wayland_display_get_wl_compositor(
          gtk_widget_get_display(GTK_WIDGET(self))));
  const guint32 number = wl_proxy_get_id((struct wl_proxy*)object);
  wl_region_destroy(object);
  if (number > most) {
    /* GDK keeps the numbers of those let go. */
    most = number + WAITING_MOST;
    use_direct(self, FALSE);
  }
}

static void sval_view_snapshot(GtkWidget* widget, GtkSnapshot* snapshot) {
  SvalView* self = SVAL_VIEW(widget);
  if (!self->texture) {
    return;
  }
  set_opaque(self);
  if (self->blur && !self->dragged) {
    /* The same node again tells GTK that nothing there changed. */
    const int width = gtk_widget_get_width(widget);
    const int height = gtk_widget_get_height(widget);
    if (!self->blur_node || self->blur_width != width ||
        self->blur_height != height) {
      g_clear_pointer(&self->blur_node, gsk_render_node_unref);
      GtkSnapshot* apart = gtk_snapshot_new();
      ask_for_blur(self, apart);
      self->blur_node = gtk_snapshot_free_to_node(apart);
      self->blur_width = width;
      self->blur_height = height;
    }
    gtk_snapshot_append_node(snapshot, self->blur_node);
  }
  /* A late picture keeps its own size, so it is never stretched. */
  const graphene_rect_t bounds = GRAPHENE_RECT_INIT(
      0, 0, self->width / self->scale, self->height / self->scale);
  if (self->solid > 0 && self->tint) {
    gtk_snapshot_push_opacity(snapshot, self->solid);
    gtk_snapshot_append_texture(
        snapshot, self->tint,
        &GRAPHENE_RECT_INIT(0, 0, gtk_widget_get_width(widget),
                            gtk_widget_get_height(widget)));
    gtk_snapshot_pop(snapshot);
  }
  const float width = bounds.size.width, height = bounds.size.height;
  if (!self->direct_holder) {
    append_part(self, snapshot, 0, 0, width, height);
    return;
  }
  /* What is left at the right and the bottom. */
  append_part(self, snapshot, self->direct_width, 0, width - self->direct_width,
              height);
  append_part(self, snapshot, 0, self->direct_height, self->direct_width,
              height - self->direct_height);
  gtk_widget_snapshot_child(widget, self->direct_holder, snapshot);
}

static void sval_view_realize(GtkWidget* widget) {
  GTK_WIDGET_CLASS(sval_view_parent_class)->realize(widget);
  GdkSurface* surface = gtk_native_get_surface(gtk_widget_get_native(widget));
  g_signal_connect_object(surface, "notify::scale",
                          G_CALLBACK(gtk_widget_queue_allocate), widget,
                          G_CONNECT_SWAPPED);
  gtk_im_context_set_client_widget(SVAL_VIEW(widget)->im, widget);
}

static void sval_view_unrealize(GtkWidget* widget) {
  GdkSurface* surface = gtk_native_get_surface(gtk_widget_get_native(widget));
  g_signal_handlers_disconnect_by_func(
      surface, G_CALLBACK(gtk_widget_queue_allocate), widget);
  gtk_im_context_set_client_widget(SVAL_VIEW(widget)->im, NULL);
  GTK_WIDGET_CLASS(sval_view_parent_class)->unrealize(widget);
}

static void unlock_pointer(SvalView* self);

static void sval_view_dispose(GObject* object) {
  SvalView* self = SVAL_VIEW(object);
  unlock_pointer(self);
  g_clear_pointer(&self->direct_holder, gtk_widget_unparent);
  self->direct = NULL;
  g_clear_handle_id(&self->size_check, g_source_remove);
  if (find_view(self->id) == self) {
    g_hash_table_remove(views, GUINT_TO_POINTER(self->id));
  }
  g_clear_handle_id(&self->still_timer, g_source_remove);
  g_clear_pointer(&self->class_name, g_free);
  g_clear_pointer(&self->blur_outline, gsk_path_unref);
  g_clear_pointer(&self->blur_node, gsk_render_node_unref);
  g_clear_handle_id(&self->opaque_timer, g_source_remove);
  g_clear_pointer(&self->opaque, cairo_region_destroy);
  g_clear_pointer(&self->opaque_next, cairo_region_destroy);
  g_clear_pointer(&self->opaque_told, cairo_region_destroy);
  g_clear_pointer(&self->fingers, g_hash_table_unref);
  g_clear_object(&self->accessible);
  g_clear_object(&self->tint);
  g_clear_object(&self->texture);
  g_clear_object(&self->im);
  g_clear_object(&self->press_device);
  g_clear_pointer(&self->press_event, gdk_event_unref);
  g_clear_object(&self->monitor);
  g_clear_pointer(&self->held, g_ptr_array_unref);
  G_OBJECT_CLASS(sval_view_parent_class)->dispose(object);
}

static void sval_view_class_init(SvalViewClass* klass) {
  GtkWidgetClass* widget = GTK_WIDGET_CLASS(klass);
  widget->size_allocate = sval_view_size_allocate;
  widget->snapshot = sval_view_snapshot;
  widget->realize = sval_view_realize;
  widget->unrealize = sval_view_unrealize;
  G_OBJECT_CLASS(klass)->dispose = sval_view_dispose;
}

/* ---- input, which goes to the engine as GTK gives it */

static uint32_t to_state(GdkModifierType s) {
  return (s & GDK_SHIFT_MASK ? MOD_SHIFT : 0) |
         (s & GDK_CONTROL_MASK ? MOD_CONTROL : 0) |
         (s & GDK_ALT_MASK ? MOD_ALT : 0) |
         (s & (GDK_SUPER_MASK | GDK_HYPER_MASK | GDK_META_MASK) ? MOD_SUPER
                                                                 : 0) |
         (s & GDK_LOCK_MASK ? MOD_CAPS_LOCK : 0) |
         (s & GDK_BUTTON1_MASK ? MOD_BUTTON1 : 0) |
         (s & GDK_BUTTON2_MASK ? MOD_BUTTON2 : 0) |
         (s & GDK_BUTTON3_MASK ? MOD_BUTTON3 : 0);
}

/* The locks and AltGr, which GTK leaves out of an event's state. */
static uint32_t event_state_of(SvalView* self) {
  GdkSeat* seat =
      gdk_display_get_default_seat(gtk_widget_get_display(GTK_WIDGET(self)));
  GdkDevice* keyboard = seat ? gdk_seat_get_keyboard(seat) : NULL;
  uint32_t state = self->alt_graph ? MOD_ALT_GRAPH : 0;
  if (keyboard) {
    state |= (gdk_device_get_num_lock_state(keyboard) ? MOD_NUM_LOCK : 0) |
             (gdk_device_get_scroll_lock_state(keyboard) ? MOD_SCROLL_LOCK : 0);
  }
  return state;
}

static uint32_t event_state(gpointer controller) {
  GtkEventController* c = GTK_EVENT_CONTROLLER(controller);
  return to_state(gtk_event_controller_get_current_event_state(c)) |
         event_state_of(SVAL_VIEW(gtk_event_controller_get_widget(c)));
}

static gboolean place_of(SvalView* self, GdkEvent* event, double* x,
                         double* y);

static uint32_t button_bit(guint button) {
  return button == 1 ? MOD_BUTTON1 : button == 2 ? MOD_BUTTON2
                                 : button == 3   ? MOD_BUTTON3
                                                 : 0;
}

static void send_button(SvalView* self, guint button, uint32_t state,
                        gboolean down, guint32 time) {
  Msg m = {.type = MSG_BUTTON, .view = self->id, .x = self->x, .y = self->y,
           .time = time,
           .code = button, .state = state, .count = self->clicks,
           .down = down};
  msg_send(sock, &m, -1);
  if (down) {
    self->buttons |= button_bit(button);
  } else {
    self->buttons &= ~button_bit(button);
  }
}

/* A release can be lost to the desktop, as when it takes the pointer. */
static void send_lost_releases(SvalView* self, uint32_t state) {
  for (guint button = 1; button <= 3; button++) {
    const uint32_t bit = button_bit(button);
    if ((self->buttons & bit) && !(state & bit)) {
      send_button(self, button, state | bit, FALSE, 0);
    }
  }
}

/* GTK's click gesture follows one button and drops the rest. */
static void on_button(SvalView* self, GdkEvent* event, gboolean down) {
  const guint button = gdk_button_event_get_button(event);
  const uint32_t state = to_state(gdk_event_get_modifier_state(event)) |
                   event_state_of(self);
  place_of(self, event, &self->x, &self->y);
  self->press_moves = FALSE;
  if (!down) {
    if (button <= 3 && !(self->buttons & button_bit(button))) {
      return; /* Sent when the desktop took the pointer. */
    }
    send_button(self, button, state, FALSE, gdk_event_get_time(event));
    return;
  }
  if (!self->popup) {
    gtk_widget_grab_focus(GTK_WIDGET(self));
  }
  int wait, distance;
  g_object_get(gtk_widget_get_settings(GTK_WIDGET(self)),
               "gtk-double-click-time", &wait, "gtk-double-click-distance",
               &distance, NULL);
  const guint32 time = gdk_event_get_time(event);
  const gboolean again = self->clicked == button &&
                         time - self->press_time <= (guint32)wait &&
                         ABS(self->x - self->press_x) <= distance &&
                         ABS(self->y - self->press_y) <= distance;
  self->clicks = again ? self->clicks + 1 : 1;
  self->clicked = button;
  self->press_x = self->x;
  self->press_y = self->y;
  self->press_time = time;
  self->press_button = (int)button;
  g_set_object(&self->press_device, gdk_event_get_device(event));
  g_clear_pointer(&self->press_event, gdk_event_unref);
  self->press_event = gdk_event_ref(event);
  send_button(self, button, state, TRUE, time);
}

/* Starts moving the window once a press that may has gone far enough. */
static gboolean moves_window(SvalView* self, double x, double y) {
  if (!self->press_moves ||
      !gtk_drag_check_threshold(GTK_WIDGET(self), (int)self->press_x,
                                (int)self->press_y, (int)x, (int)y)) {
    return FALSE;
  }
  self->press_moves = FALSE;
  GtkWidget* root = self->holder;
  graphene_point_t p;
  double sx, sy;
  gtk_native_get_surface_transform(GTK_NATIVE(root), &sx, &sy);
  if (!gtk_widget_compute_point(
          GTK_WIDGET(self), root,
          &GRAPHENE_POINT_INIT(self->press_x, self->press_y), &p)) {
    return FALSE;
  }
  gdk_toplevel_begin_move(
      GDK_TOPLEVEL(gtk_native_get_surface(GTK_NATIVE(root))),
      self->press_device, self->press_button, p.x + sx, p.y + sy,
      self->press_time);
  return TRUE;
}

static void on_motion(GtkEventControllerMotion* c, double x, double y,
                      SvalView* self) {
  self->x = x;
  self->y = y;
  if (moves_window(self, x, y)) {
    /* The desktop takes the pointer from here, and no release follows. */
    send_button(self, 1, MOD_BUTTON1, FALSE, 0);
    return;
  }
  const uint32_t state = event_state(c);
  send_lost_releases(self, state);
  Msg m = {.type = MSG_MOTION, .view = self->id, .x = x, .y = y,
           .time = gtk_event_controller_get_current_event_time(
               GTK_EVENT_CONTROLLER(c)),
           .state = state};
  msg_send(sock, &m, -1);
}

/* ---- the pointer held in place for a page, which GTK has no call for */

static void on_mouse(void* data, struct zwp_relative_pointer_v1* mouse,
                     uint32_t time_high, uint32_t time_low, wl_fixed_t dx,
                     wl_fixed_t dy, wl_fixed_t own_dx, wl_fixed_t own_dy) {
  SvalView* self = data;
  const uint64_t time = (uint64_t)time_high << 32 | time_low;
  GdkSeat* seat =
      gdk_display_get_default_seat(gtk_widget_get_display(GTK_WIDGET(self)));
  GdkModifierType held = 0;
  GdkSurface* surface = gtk_native_get_surface(
      gtk_widget_get_native(GTK_WIDGET(self)));
  if (surface) {
    gdk_surface_get_device_position(surface, gdk_seat_get_pointer(seat), NULL,
                                    NULL, &held);
  }
  Msg m = {.type = MSG_MOVED_BY, .view = self->id,
           .time = (uint32_t)(time / 1000),
           .dx = wl_fixed_to_double(self->unaccelerated ? own_dx : dx),
           .dy = wl_fixed_to_double(self->unaccelerated ? own_dy : dy),
           .state = to_state(held) | event_state_of(self)};
  msg_send(sock, &m, -1);
}

static void unlock_pointer(SvalView* self) {
  g_clear_pointer(&self->mouse, zwp_relative_pointer_v1_destroy);
  g_clear_pointer(&self->locked, zwp_locked_pointer_v1_destroy);
}

static void lock_pointer(SvalView* self, gboolean unaccelerated) {
  unlock_pointer(self);
  self->unaccelerated = unaccelerated;
  GdkDisplay* display = gtk_widget_get_display(GTK_WIDGET(self));
  GdkSeat* seat = gdk_display_get_default_seat(display);
  GdkDevice* device = seat ? gdk_seat_get_pointer(seat) : NULL;
  GtkNative* native = gtk_widget_get_native(GTK_WIDGET(self));
  GdkSurface* surface = native ? gtk_native_get_surface(native) : NULL;
  if (!constraints || !mice || !device || !surface) {
    return;
  }
  struct wl_pointer* pointer = gdk_wayland_device_get_wl_pointer(device);
  struct wl_surface* under = gdk_wayland_surface_get_wl_surface(surface);
  if (!pointer || !under) {
    return;
  }
  static const struct zwp_relative_pointer_v1_listener listener = {
      .relative_motion = on_mouse};
  self->locked = zwp_pointer_constraints_v1_lock_pointer(
      constraints, under, pointer, NULL,
      ZWP_POINTER_CONSTRAINTS_V1_LIFETIME_PERSISTENT);
  self->mouse =
      zwp_relative_pointer_manager_v1_get_relative_pointer(mice, pointer);
  zwp_relative_pointer_v1_add_listener(self->mouse, &listener, self);
}

static void on_leave(GtkEventControllerMotion* c, SvalView* self) {
  Msg m = {.type = MSG_LEAVE, .view = self->id, .x = self->x, .y = self->y};
  msg_send(sock, &m, -1);
}

/* Scrolls, touchpad gestures and touches go on as they come, for the engine
 * has its own glide, zoom and taps. */

static void send_gesture(uint32_t type, SvalView* self, GdkEvent* event,
                         uint32_t code, double dx, double dy, double scale,
                         int32_t count) {
  Msg m = {.type = type, .view = self->id, .x = self->x, .y = self->y,
           .time = gdk_event_get_time(event),
           .scale = scale, .dx = dx, .dy = dy, .code = code,
           .state = to_state(gdk_event_get_modifier_state(event)),
           .count = count};
  msg_send(sock, &m, -1);
}

static void on_wheel_or_pan(SvalView* self, GdkEvent* event) {
  double dx = 0, dy = 0;
  gdk_scroll_event_get_deltas(event, &dx, &dy);
  /* A fine wheel gives part of a step as well as the way it turns. */
  if (dx == 0 && dy == 0) {
    switch (gdk_scroll_event_get_direction(event)) {
      case GDK_SCROLL_UP: dy = -1; break;
      case GDK_SCROLL_DOWN: dy = 1; break;
      case GDK_SCROLL_LEFT: dx = -1; break;
      case GDK_SCROLL_RIGHT: dx = 1; break;
      default: break;
    }
  }
  const gboolean pixels =
      gdk_scroll_event_get_unit(event) == GDK_SCROLL_UNIT_SURFACE;
  /* Only a touchpad says when its fingers lift. */
  if (pixels && gdk_device_get_source(gdk_event_get_device(event)) ==
                    GDK_SOURCE_TOUCHPAD) {
    const gboolean stop = gdk_scroll_event_is_stop(event);
    if (stop && !self->panning) {
      return;
    }
    send_gesture(MSG_PAN, self, event,
                 stop            ? GESTURE_END
                 : self->panning ? GESTURE_MOVE
                                 : GESTURE_BEGIN,
                 dx, dy, 1, 0);
    self->panning = !stop;
    return;
  }
  if (dx != 0 || dy != 0) {
    send_gesture(MSG_SCROLL, self, event, 0, dx, dy, 1, pixels);
  }
}

static uint32_t to_gesture(GdkTouchpadGesturePhase phase) {
  switch (phase) {
    case GDK_TOUCHPAD_GESTURE_PHASE_BEGIN: return GESTURE_BEGIN;
    case GDK_TOUCHPAD_GESTURE_PHASE_UPDATE: return GESTURE_MOVE;
    case GDK_TOUCHPAD_GESTURE_PHASE_END: return GESTURE_END;
    default: return GESTURE_CANCEL;
  }
}

static gboolean place_of(SvalView* self, GdkEvent* event, double* x,
                         double* y) {
  GtkNative* native = gtk_widget_get_native(GTK_WIDGET(self));
  double sx, sy, ox, oy;
  graphene_point_t p;
  if (!gdk_event_get_position(event, &sx, &sy)) {
    return FALSE;
  }
  gtk_native_get_surface_transform(native, &ox, &oy);
  if (!gtk_widget_compute_point(GTK_WIDGET(native), GTK_WIDGET(self),
                                &GRAPHENE_POINT_INIT(sx - ox, sy - oy), &p)) {
    return FALSE;
  }
  *x = p.x;
  *y = p.y;
  return TRUE;
}

static void on_touch(SvalView* self, GdkEvent* event, GdkEventType type) {
  GdkEventSequence* finger = gdk_event_get_event_sequence(event);
  static int32_t last;
  if (type == GDK_TOUCH_BEGIN) {
    g_hash_table_insert(self->fingers, finger, GINT_TO_POINTER(++last));
  }
  const int32_t id =
      GPOINTER_TO_INT(g_hash_table_lookup(self->fingers, finger));
  if (!id) {
    return;
  }
  place_of(self, event, &self->x, &self->y);
  uint32_t code = type == GDK_TOUCH_BEGIN    ? GESTURE_BEGIN
                  : type == GDK_TOUCH_UPDATE ? GESTURE_MOVE
                  : type == GDK_TOUCH_END    ? GESTURE_END
                                             : GESTURE_CANCEL;
  if (type == GDK_TOUCH_BEGIN) {
    if (!self->popup) {
      gtk_widget_grab_focus(GTK_WIDGET(self));
    }
    self->press_moves = FALSE;
    self->press_x = self->x;
    self->press_y = self->y;
    self->press_time = gdk_event_get_time(event);
    self->press_button = 0;
    g_set_object(&self->press_device, gdk_event_get_device(event));
  } else if (type == GDK_TOUCH_UPDATE && moves_window(self, self->x, self->y)) {
    /* The desktop takes the finger from here. */
    code = GESTURE_CANCEL;
  }
  send_gesture(MSG_TOUCH, self, event, code, 0, 0, 1, id);
  if (code == GESTURE_CANCEL || code == GESTURE_END) {
    self->press_moves = FALSE;
    g_hash_table_remove(self->fingers, finger);
  }
}

static gboolean on_event(GtkEventControllerLegacy* c, GdkEvent* event,
                         SvalView* self) {
  const GdkEventType type = gdk_event_get_event_type(event);
  switch (type) {
    case GDK_BUTTON_PRESS:
    case GDK_BUTTON_RELEASE:
      on_button(self, event, type == GDK_BUTTON_PRESS);
      return GDK_EVENT_STOP;
    case GDK_SCROLL:
      on_wheel_or_pan(self, event);
      return GDK_EVENT_STOP;
    case GDK_TOUCHPAD_HOLD: {
      /* Fingers put down stop a glide. Once they move, a pan begins. */
      const uint32_t phase =
          to_gesture(gdk_touchpad_event_get_gesture_phase(event));
      if (phase != GESTURE_MOVE) {
        send_gesture(MSG_PAN, self, event,
                     phase == GESTURE_BEGIN ? GESTURE_REST : GESTURE_CANCEL, 0,
                     0, 1, 0);
      }
      return GDK_EVENT_STOP;
    }
    case GDK_TOUCHPAD_PINCH: {
      /* Three fingers and more are the desktop's. */
      if (gdk_touchpad_event_get_n_fingers(event) > 2) {
        return GDK_EVENT_PROPAGATE;
      }
      double dx = 0, dy = 0;
      gdk_touchpad_event_get_deltas(event, &dx, &dy);
      send_gesture(MSG_PINCH, self, event,
                   to_gesture(gdk_touchpad_event_get_gesture_phase(event)), dx,
                   dy, gdk_touchpad_event_get_pinch_scale(event), 0);
      return GDK_EVENT_STOP;
    }
    case GDK_TOUCH_BEGIN:
    case GDK_TOUCH_UPDATE:
    case GDK_TOUCH_END:
    case GDK_TOUCH_CANCEL:
      on_touch(self, event, type);
      return GDK_EVENT_STOP;
    default:
      return GDK_EVENT_PROPAGATE;
  }
}

/* What the input method did while a key was with it, sent once the key is. */
typedef struct {
  Msg msg;
  int fd;
} HeldText;

static void held_free(gpointer data) {
  HeldText* held = data;
  if (held->fd >= 0) {
    close(held->fd);
  }
  g_free(held);
}

static int file_of(const void* bytes, gsize length) {
  const int fd = memfd_create("sval", MFD_CLOEXEC);
  for (gsize done = 0; fd >= 0 && done < length;) {
    const ssize_t n = write(fd, (const char*)bytes + done, length - done);
    if (n <= 0) {
      close(fd);
      return -1;
    }
    done += (gsize)n;
  }
  return fd;
}

/* Takes the file. */
static void send_text(SvalView* self, const Msg* m, int fd) {
  if (self->in_key) {
    HeldText* held = g_new0(HeldText, 1);
    held->msg = *m;
    held->fd = fd;
    g_ptr_array_add(self->held, held);
    return;
  }
  msg_send(sock, m, fd);
  if (fd >= 0) {
    close(fd);
  }
}

static void on_commit(GtkIMContext* im, const char* text, SvalView* self) {
  if (self->im_resets || !*text) {
    return;
  }
  Msg m = {.type = MSG_TEXT, .view = self->id};
  const gsize length = strlen(text);
  if (length < sizeof m.text) {
    memcpy(m.text, text, length);
    send_text(self, &m, -1);
  } else {
    send_text(self, &m, file_of(text, length));
  }
}

static uint32_t pango_rgb(const PangoAttribute* attribute) {
  const PangoColor* c = &((const PangoAttrColor*)attribute)->color;
  return (uint32_t)(c->red >> 8) << 16 | (uint32_t)(c->green >> 8) << 8 |
         (uint32_t)(c->blue >> 8);
}

static void on_preedit(GtkIMContext* im, SvalView* self) {
  if (self->im_resets) {
    return;
  }
  g_autofree char* text = NULL;
  PangoAttrList* attributes = NULL;
  int cursor = 0;
  gtk_im_context_get_preedit_string(im, &text, &attributes, &cursor);
  const gsize length = text ? strlen(text) : 0;
  Msg m = {.type = MSG_PREEDIT, .view = self->id, .count = cursor};
  int fd = -1;
  if (length) {
    g_autoptr(GByteArray) data = g_byte_array_new();
    uint32_t count = 0;
    g_byte_array_append(data, (const guint8*)&count, sizeof count);
    PangoAttrIterator* at =
        attributes ? pango_attr_list_get_iterator(attributes) : NULL;
    if (at) {
      do {
        int start, end;
        pango_attr_iterator_range(at, &start, &end);
        end = MIN(end, (int)length);
        if (start >= end) {
          continue; /* ibus-chewing ends with one. */
        }
        PreeditClause clause = {.start = (uint32_t)start, .end = (uint32_t)end};
        PangoAttribute* a;
        if ((a = pango_attr_iterator_get(at, PANGO_ATTR_UNDERLINE))) {
          clause.underline = (uint32_t)((PangoAttrInt*)a)->value;
        }
        if ((a = pango_attr_iterator_get(at, PANGO_ATTR_UNDERLINE_COLOR))) {
          clause.has |= CLAUSE_UNDERLINE;
          clause.underline_color = pango_rgb(a);
        }
        if ((a = pango_attr_iterator_get(at, PANGO_ATTR_FOREGROUND))) {
          clause.has |= CLAUSE_FOREGROUND;
          clause.foreground = pango_rgb(a);
        }
        if ((a = pango_attr_iterator_get(at, PANGO_ATTR_BACKGROUND))) {
          clause.has |= CLAUSE_BACKGROUND;
          clause.background = pango_rgb(a);
        }
        g_byte_array_append(data, (const guint8*)&clause, sizeof clause);
        count++;
      } while (pango_attr_iterator_next(at));
      pango_attr_iterator_destroy(at);
    }
    memcpy(data->data, &count, sizeof count);
    g_byte_array_append(data, (const guint8*)text, (guint)length);
    fd = file_of(data->data, data->len);
  }
  if (attributes) {
    pango_attr_list_unref(attributes);
  }
  send_text(self, &m, fd);
}

static uint32_t key_character(guint keyval) {
  const guint32 c = gdk_keyval_to_unicode(keyval);
  return c >= 0x20 && c != 0x7f ? c : 0;
}

/* The first layout that types Latin letters, or -1. */
static int latin_layout(GdkDisplay* display, int layout) {
  g_autofree GdkKeymapKey* keys = NULL;
  int count = 0, first = -1;
  if (!gdk_display_map_keyval(display, GDK_KEY_a, &keys, &count)) {
    return -1;
  }
  for (int i = 0; i < count; i++) {
    if (keys[i].group == layout) {
      return layout;
    }
    if (first < 0 || keys[i].group < first) {
      first = keys[i].group;
    }
  }
  return first;
}

static KeyInfo key_info(GdkEvent* event, guint keyval, guint keycode) {
  GdkDisplay* display = gdk_event_get_display(event);
  const int layout = (int)gdk_key_event_get_layout(event);
  const int latin = latin_layout(display, layout);
  KeyInfo key = {.own = key_character(keyval),
                 .level = gdk_key_event_get_level(event)};
  guint v;
  if (gdk_display_translate_key(display, keycode, 0, layout, &v, NULL, NULL,
                                NULL)) {
    key.plain_keyval = v;
    key.plain = key_character(v);
  }
  if (gdk_display_translate_key(display, keycode, GDK_SHIFT_MASK, layout, &v,
                                NULL, NULL, NULL)) {
    key.shifted = key_character(v);
  }
  if (latin >= 0) {
    if (gdk_display_translate_key(display, keycode, 0, latin, &v, NULL, NULL,
                                  NULL)) {
      key.latin = key_character(v);
    }
    if (gdk_display_translate_key(display, keycode, GDK_SHIFT_MASK, latin, &v,
                                  NULL, NULL, NULL)) {
      key.latin_shifted = key_character(v);
    }
    if (latin != layout) {
      key.flags |= KEY_HAS_LATIN;
    }
  }
  return key;
}

/* GTK's state is from before the key, and the engine's is from after it. */
static uint32_t own_modifier(guint keyval) {
  switch (keyval) {
    case GDK_KEY_Shift_L:
    case GDK_KEY_Shift_R:
      return MOD_SHIFT;
    case GDK_KEY_Control_L:
    case GDK_KEY_Control_R:
      return MOD_CONTROL;
    case GDK_KEY_Alt_L:
    case GDK_KEY_Alt_R:
      return MOD_ALT;
    case GDK_KEY_Super_L:
    case GDK_KEY_Super_R:
    case GDK_KEY_Hyper_L:
    case GDK_KEY_Hyper_R:
    case GDK_KEY_Meta_L:
    case GDK_KEY_Meta_R:
      return MOD_SUPER;
    case GDK_KEY_ISO_Level3_Shift:
    case GDK_KEY_ISO_Level5_Shift:
    case GDK_KEY_Mode_switch:
      return MOD_ALT_GRAPH;
    default:
      return 0;
  }
}

static gboolean starts_sequence(guint keyval) {
  return keyval == GDK_KEY_Multi_key ||
         (keyval >= GDK_KEY_dead_grave && keyval <= GDK_KEY_dead_greek);
}

static void send_key(SvalView* self, GtkEventControllerKey* c, guint keyval,
                     guint keycode, gboolean down, uint32_t flags,
                     const char* text) {
  GdkEvent* event =
      gtk_event_controller_get_current_event(GTK_EVENT_CONTROLLER(c));
  const uint32_t modifier = own_modifier(keyval);
  if (modifier == MOD_ALT_GRAPH) {
    self->alt_graph = down;
  }
  const uint32_t state = event_state(c);
  Msg m = {.type = MSG_KEY, .view = self->id, .code = keyval,
           .time = gdk_event_get_time(event),
           .state = down ? state | modifier : state & ~modifier,
           .count = (int32_t)keycode, .down = down,
           .key = key_info(event, keyval, keycode)};
  m.key.flags |= flags;
  if (text) {
    g_strlcpy(m.text, text, sizeof m.text);
  } else if (m.key.own) {
    m.text[g_unichar_to_utf8(m.key.own, m.text)] = 0;
  }
  msg_send(sock, &m, -1);
}

/* The character a key typed through the input method: its own, or what a dead
 * key or Compose sequence made with it. Anything else the method commits is
 * text of its own, even one character: a word chosen with Enter is no Enter. */
static const char* typed_by(SvalView* self, guint keyval, gboolean sequence) {
  const char* typed = NULL;
  for (guint i = 0; i < self->held->len; i++) {
    const HeldText* held = g_ptr_array_index(self->held, i);
    if (held->msg.type != MSG_TEXT) {
      if (held->fd >= 0) {
        return NULL;
      }
      continue;
    }
    if (typed || held->fd >= 0) {
      return NULL;
    }
    typed = held->msg.text;
  }
  if (!typed || *g_utf8_next_char(typed)) {
    return NULL;
  }
  return sequence || g_utf8_get_char(typed) == key_character(keyval) ? typed
                                                                     : NULL;
}

static void send_held(SvalView* self, gboolean text_too) {
  for (guint i = 0; i < self->held->len; i++) {
    const HeldText* held = g_ptr_array_index(self->held, i);
    if (text_too || held->msg.type != MSG_TEXT) {
      msg_send(sock, &held->msg, held->fd);
    }
  }
}

static gboolean on_key_pressed(GtkEventControllerKey* c, guint keyval,
                               guint keycode, GdkModifierType state,
                               SvalView* self) {
  const uint32_t repeats = self->key_down == keycode ? KEY_REPEATS : 0;
  self->key_down = keycode;
  if (!self->im_on) {
    send_key(self, c, keyval, keycode, TRUE, repeats, NULL);
    return GDK_EVENT_STOP;
  }
  g_ptr_array_set_size(self->held, 0);
  self->in_key = TRUE;
  const gboolean taken = gtk_im_context_filter_keypress(
      self->im,
      gtk_event_controller_get_current_event(GTK_EVENT_CONTROLLER(c)));
  self->in_key = FALSE;
  const gboolean sequence = self->in_sequence || starts_sequence(keyval);
  if (!taken) {
    /* The method lets go of what it held before it passes a key on. */
    self->in_sequence = FALSE;
    send_held(self, TRUE);
    send_key(self, c, keyval, keycode, TRUE, repeats, NULL);
    return GDK_EVENT_STOP;
  }
  const char* typed = typed_by(self, keyval, sequence);
  if (typed) {
    self->in_sequence = FALSE;
    send_held(self, FALSE);
    send_key(self, c, keyval, keycode, TRUE, repeats, typed);
    return GDK_EVENT_STOP;
  }
  /* A key that only shifts the next one leaves the sequence open. */
  gboolean committed = FALSE;
  for (guint i = 0; i < self->held->len; i++) {
    const HeldText* held = g_ptr_array_index(self->held, i);
    committed |= held->msg.type == MSG_TEXT;
  }
  self->in_sequence = sequence && !committed;
  send_key(self, c, keyval, keycode, TRUE,
           repeats | KEY_TAKEN | (sequence ? KEY_COMPOSES : 0), NULL);
  send_held(self, TRUE);
  return GDK_EVENT_STOP;
}

static void on_key_released(GtkEventControllerKey* c, guint keyval,
                            guint keycode, GdkModifierType state,
                            SvalView* self) {
  if (self->key_down == keycode) {
    self->key_down = 0;
  }
  if (self->im_on) {
    gtk_im_context_filter_keypress(
        self->im,
        gtk_event_controller_get_current_event(GTK_EVENT_CONTROLLER(c)));
  }
  send_key(self, c, keyval, keycode, FALSE, 0, NULL);
}

/* The method has the focus only while there is something to write in, for a
 * keyboard on the screen comes and goes with it. */
static void on_focus(GtkEventController* c, SvalView* self) {
  self->focused = TRUE;
  if (self->im_on) {
    gtk_im_context_focus_in(self->im);
  }
}

static void on_blur(GtkEventController* c, SvalView* self) {
  self->focused = FALSE;
  self->key_down = 0;
  self->alt_graph = FALSE;
  self->in_sequence = FALSE;
  if (self->im_on) {
    gtk_im_context_focus_out(self->im);
  }
}

/* What the method says of the text it loses is not sent: the engine has made
 * its own end of that text. */
static void reset_input(SvalView* self) {
  self->im_resets = TRUE;
  self->in_sequence = FALSE;
  gtk_im_context_reset(self->im);
  if (self->focused && self->im_on) {
    gtk_im_context_focus_out(self->im);
    gtk_im_context_focus_in(self->im);
  }
  self->im_resets = FALSE;
}

static void set_input(SvalView* self, const Msg* m) {
  guint purpose;
  guint hints;
  g_object_get(self->im, "input-purpose", &purpose, "input-hints", &hints,
               NULL);
  const gboolean differs = purpose != m->code || hints != m->state;
  if (self->im_on && (!m->down || differs)) {
    self->im_resets = TRUE;
    self->in_sequence = FALSE;
    gtk_im_context_reset(self->im);
    if (self->focused) {
      gtk_im_context_focus_out(self->im);
    }
    self->im_resets = FALSE;
    self->im_on = FALSE;
  }
  if (differs) {
    g_object_set(self->im, "input-purpose", m->code, "input-hints", m->state,
                 NULL);
  }
  if (m->down && !self->im_on) {
    self->im_on = TRUE;
    if (self->focused) {
      gtk_im_context_focus_in(self->im);
    }
  }
  if (m->down && m->count) {
    gtk_im_context_activate_osk(self->im, NULL);
  }
}

static void sval_view_init(SvalView* self) {
  GtkWidget* widget = GTK_WIDGET(self);
  self->scale = 1.0;
  self->held = g_ptr_array_new_with_free_func(held_free);
  gtk_widget_set_hexpand(widget, TRUE);
  gtk_widget_set_vexpand(widget, TRUE);
  gtk_widget_set_overflow(widget, GTK_OVERFLOW_HIDDEN);
  gtk_widget_add_css_class(widget, "sval-view");

  GtkEventController* c = gtk_event_controller_motion_new();
  g_signal_connect(c, "enter", G_CALLBACK(on_motion), self);
  g_signal_connect(c, "motion", G_CALLBACK(on_motion), self);
  g_signal_connect(c, "leave", G_CALLBACK(on_leave), self);
  gtk_widget_add_controller(widget, c);

  self->fingers = g_hash_table_new(NULL, NULL);
  c = gtk_event_controller_legacy_new();
  gtk_event_controller_set_propagation_phase(c, GTK_PHASE_CAPTURE);
  g_signal_connect(c, "event", G_CALLBACK(on_event), self);
  gtk_widget_add_controller(widget, c);

  self->im = gtk_im_multicontext_new();
  g_signal_connect(self->im, "commit", G_CALLBACK(on_commit), self);
  g_signal_connect(self->im, "preedit-changed", G_CALLBACK(on_preedit), self);

  c = gtk_event_controller_key_new();
  g_signal_connect(c, "key-pressed", G_CALLBACK(on_key_pressed), self);
  g_signal_connect(c, "key-released", G_CALLBACK(on_key_released), self);
  gtk_widget_add_controller(widget, c);

  c = gtk_event_controller_focus_new();
  g_signal_connect(c, "enter", G_CALLBACK(on_focus), self);
  g_signal_connect(c, "leave", G_CALLBACK(on_blur), self);
  gtk_widget_add_controller(widget, c);
}

static void take_drops(SvalView* self);

static SvalView* view_new(uint32_t id, GtkWidget* holder, gboolean popup) {
  SvalView* view = g_object_new(SVAL_TYPE_VIEW, NULL);
  view->id = id;
  view->holder = holder;
  view->popup = popup;
  /* Keys go to the window, where the engine's menus take them. */
  gtk_widget_set_focusable(GTK_WIDGET(view), !popup);
  g_hash_table_insert(views, GUINT_TO_POINTER(id), view);
  take_drops(view);
  return view;
}

/* ---- windows */

static void raise_by_token(const char* token, uint32_t id) {
  SvalView* view = find_view(id);
  if (view && GTK_IS_WINDOW(view->holder)) {
    gtk_window_set_startup_id(GTK_WINDOW(view->holder), token);
  }
}

/* A window opened behind the one in use. Desktops give a new window the
 * keyboard, and the window in front gets it back with leave asked for while it
 * still had it. The engine hears of neither change. */
#define KEEP_FRONT_MS 500
static struct {
  uint32_t front, behind; /* 0 while no window is opening so */
  char* token;
} keep;

/* The engine draws in step with the window used last. Two on screens of their
 * own draw at different times. */
static void on_frame_clock(GdkFrameClock* clock, SvalView* self) {
  check_waiting(self);
  GtkWindow* active = gtk_application_get_active_window(app);
  if (active && GTK_WIDGET(active) != self->holder) {
    return;
  }
  gint64 interval = 0;
  gdk_frame_clock_get_refresh_info(clock, gdk_frame_clock_get_frame_time(clock),
                                   &interval, NULL);
  Msg m = {.type = MSG_FRAME_CLOCK, .view = self->id,
           .x = (double)g_get_monotonic_time(), .y = (double)interval};
  msg_send(sock, &m, -1);
}

static void send_window_state(SvalView* self) {
  GtkWindow* window = GTK_WINDOW(self->holder);
  GdkSurface* surface = gtk_native_get_surface(GTK_NATIVE(window));
  const GdkToplevelState s =
      surface ? gdk_toplevel_get_state(GDK_TOPLEVEL(surface)) : 0;
  /* GTK calls a window active by the keyboard's focus, and a tablet may have
   * no keyboard. The seat names one even then. */
  GdkSeat* seat =
      gdk_display_get_default_seat(gtk_widget_get_display(GTK_WIDGET(window)));
  const gboolean keys =
      seat && gdk_wayland_device_get_wl_keyboard(gdk_seat_get_keyboard(seat));
  const gboolean active = keys ? gtk_window_is_active(window)
                               : (s & GDK_TOPLEVEL_STATE_FOCUSED) != 0;
  if (active && self->id == keep.behind && keep.token) {
    g_autofree char* token = g_steal_pointer(&keep.token);
    raise_by_token(token, keep.front);
  }
  const gboolean says_active =
      keep.behind && self->id == keep.behind  ? FALSE
      : keep.behind && self->id == keep.front ? TRUE
                                              : active;
  Msg m = {.type = MSG_STATE, .view = self->id};
  m.state = (says_active ? STATE_ACTIVE : 0) |
            (gtk_window_is_maximized(window) ? STATE_MAXIMIZED : 0) |
            (gtk_window_is_fullscreen(window) ? STATE_FULLSCREEN : 0) |
            (s & GDK_TOPLEVEL_STATE_TILED ? STATE_TILED : 0) |
            (s & GDK_TOPLEVEL_STATE_SUSPENDED ? STATE_HIDDEN : 0);
  if (m.state != self->sent_state) {
    self->sent_state = m.state;
    msg_send(sock, &m, -1);
  }
}

static gboolean on_close(GtkWindow* window, SvalView* view) {
  send_simple(MSG_CLOSE, view);
  return TRUE; /* The engine hides the window if it agrees. */
}

/* Docks and window rules know a window by this name. GDK takes it once the
 * window is mapped, which is before the desktop shows it. */
static void apply_class(SvalView* view) {
  GdkSurface* surface = gtk_native_get_surface(GTK_NATIVE(view->holder));
  if (surface && GDK_IS_WAYLAND_TOPLEVEL(surface) && view->class_name &&
      *view->class_name) {
    gdk_wayland_toplevel_set_application_id(GDK_TOPLEVEL(surface),
                                            view->class_name);
  }
}

static void set_class(SvalView* view, const char* name) {
  g_set_str(&view->class_name, name);
  apply_class(view);
}

static void send_screen(uint32_t view, GdkMonitor* monitor) {
  GdkRectangle area;
  gdk_monitor_get_geometry(monitor, &area);
  Msg m = {.type = MSG_SCREEN,
           .view = view,
           .width = area.width,
           .height = area.height,
           .scale = gdk_monitor_get_scale(monitor),
           .count = (gdk_monitor_get_refresh_rate(monitor) + 500) / 1000};
  msg_send(sock, &m, -1);
}

static void on_monitor_changed(SvalView* view) {
  send_screen(view->id, view->monitor);
}

static void on_monitor(GdkSurface* surface, GdkMonitor* monitor,
                       SvalView* view) {
  send_screen(view->id, monitor);
  if (view->monitor == monitor) {
    return;
  }
  if (view->monitor) {
    g_signal_handlers_disconnect_by_data(view->monitor, view);
  }
  g_set_object(&view->monitor, monitor);
  for (const char* const* what =
           (const char* const[]){"notify::geometry", "notify::scale",
                                 "notify::refresh-rate", NULL};
       *what; what++) {
    g_signal_connect_object(monitor, *what, G_CALLBACK(on_monitor_changed),
                            view, G_CONNECT_SWAPPED);
  }
}

static void on_window_realized(GtkWidget* window, SvalView* view) {
  g_signal_connect_object(gtk_native_get_surface(GTK_NATIVE(window)),
                          "enter-monitor", G_CALLBACK(on_monitor), view, 0);
  g_signal_connect_object(gtk_native_get_surface(GTK_NATIVE(window)),
                          "notify::state", G_CALLBACK(send_window_state), view,
                          G_CONNECT_SWAPPED);
  g_signal_connect_object(gtk_widget_get_frame_clock(window), "before-paint",
                          G_CALLBACK(on_frame_clock), view, 0);
}

/* A size the desktop sent before it heard of the one asked for puts GTK back
 * to the old size, and the new one is lost. So it is asked for again, a few
 * times, for the desktop may also mean it. */
#define SIZE_CHECK_MS 40
#define SIZE_ASKS 4

static gboolean check_size(gpointer data) {
  SvalView* view = data;
  GtkWindow* window = GTK_WINDOW(view->holder);
  GdkSurface* surface = gtk_native_get_surface(GTK_NATIVE(window));
  const GdkToplevelState s =
      surface ? gdk_toplevel_get_state(GDK_TOPLEVEL(surface)) : 0;
  const gboolean placed =
      s & (GDK_TOPLEVEL_STATE_MAXIMIZED | GDK_TOPLEVEL_STATE_FULLSCREEN |
           GDK_TOPLEVEL_STATE_TILED);
  if (++view->asks > SIZE_ASKS || placed || !surface) {
    view->size_check = 0;
    return G_SOURCE_REMOVE;
  }
  if (gtk_widget_get_width(GTK_WIDGET(view)) != view->asked_width ||
      gtk_widget_get_height(GTK_WIDGET(view)) != view->asked_height) {
    gtk_window_set_default_size(window, view->asked_width, view->asked_height);
    gtk_widget_queue_resize(GTK_WIDGET(window));
  }
  return G_SOURCE_CONTINUE;
}

static void make_window(const Msg* m) {
  SvalView* view = find_view(m->view);
  if (!view) {
    GtkWidget* window = gtk_application_window_new(app);
    gtk_widget_add_css_class(window, "sval");
    gtk_window_set_title(GTK_WINDOW(window), "Sval");
    /* A title bar of its own keeps GTK's shadow, corners and resize edges,
     * and hidden it leaves the whole window to the engine. */
    GtkWidget* titlebar = gtk_box_new(GTK_ORIENTATION_HORIZONTAL, 0);
    gtk_widget_set_visible(titlebar, FALSE);
    gtk_window_set_titlebar(GTK_WINDOW(window), titlebar);
    gtk_widget_set_overflow(window, GTK_OVERFLOW_HIDDEN);
    view = view_new(m->view, window, FALSE);
    add_direct(view);
    gtk_window_set_child(GTK_WINDOW(window), GTK_WIDGET(view));
    g_signal_connect(window, "close-request", G_CALLBACK(on_close), view);
    GtkEventController* back = gtk_event_controller_motion_new();
    gtk_event_controller_set_propagation_phase(back, GTK_PHASE_CAPTURE);
    g_signal_connect_swapped(back, "enter", G_CALLBACK(on_pointer_back), view);
    g_signal_connect_swapped(back, "motion", G_CALLBACK(on_pointer_back), view);
    gtk_widget_add_controller(window, back);
    g_signal_connect(window, "realize", G_CALLBACK(on_window_realized), view);
    g_signal_connect_object(window, "notify::is-active",
                            G_CALLBACK(send_window_state), view,
                            G_CONNECT_SWAPPED);
    g_signal_connect_data(window, "map", G_CALLBACK(apply_class), view, NULL,
                          G_CONNECT_SWAPPED | G_CONNECT_AFTER);
    set_class(view, m->text);
  }
  if (m->width > 0 && m->height > 0) {
    gtk_window_set_default_size(GTK_WINDOW(view->holder), m->width, m->height);
    if (gtk_widget_get_mapped(view->holder)) {
      view->asked_width = m->width;
      view->asked_height = m->height;
      view->asks = 0;
      if (!view->size_check) {
        view->size_check = g_timeout_add(SIZE_CHECK_MS, check_size, view);
      }
    }
  }
}

static gboolean stop_keeping(gpointer data) {
  SvalView* const both[] = {find_view(keep.front), find_view(keep.behind)};
  keep.front = keep.behind = 0;
  g_clear_pointer(&keep.token, g_free);
  for (guint i = 0; i < G_N_ELEMENTS(both); i++) {
    if (both[i]) {
      send_window_state(both[i]);
    }
  }
  return G_SOURCE_REMOVE;
}

static void show_behind(const char* token, uint32_t id) {
  SvalView* view = find_view(id);
  if (!view) {
    stop_keeping(NULL);
    return;
  }
  g_free(keep.token);
  keep.token = g_strdup(token);
  gtk_widget_set_visible(view->holder, TRUE);
  g_timeout_add(KEEP_FRONT_MS, stop_keeping, NULL);
}

static void present_behind(SvalView* view) {
  SvalView* front = NULL;
  GHashTableIter i;
  gpointer value;
  g_hash_table_iter_init(&i, views);
  while (!front && g_hash_table_iter_next(&i, NULL, &value)) {
    SvalView* v = value;
    front = v != view && !v->popup && (v->sent_state & STATE_ACTIVE) ? v : NULL;
  }
  if (!front || keep.behind || !ask_for_token(show_behind, view->id)) {
    gtk_widget_set_visible(view->holder, TRUE);
    return;
  }
  keep.front = front->id;
  keep.behind = view->id;
}

/* The desktop places a window by its name and title, which come first. */
static void present(SvalView* view, const char* token) {
  if (*token) {
    gtk_window_set_startup_id(GTK_WINDOW(view->holder), token);
  }
  /* A window on screen is raised by the token, and asking again without one
   * would be refused. */
  if (!*token || !gtk_widget_get_mapped(view->holder)) {
    gtk_window_present(GTK_WINDOW(view->holder));
  }
  if (!*token) {
    ask_for_token(raise_by_token, view->id);
  }
  gtk_widget_grab_focus(GTK_WIDGET(view));
}

/* ---- popups, which the engine opens, moves and closes */

/* Holds a popup's view and leaves the view's outer pixels, the room for its
 * shadow, outside its own size. GTK and the desktop then keep what the user
 * sees of the popup on the screen, and the room may reach past its edge. */
#define SVAL_TYPE_INSET (sval_inset_get_type())
G_DECLARE_FINAL_TYPE(SvalInset, sval_inset, SVAL, INSET, GtkWidget)
struct _SvalInset {
  GtkWidget parent;
  int room;
};
G_DEFINE_FINAL_TYPE(SvalInset, sval_inset, GTK_TYPE_WIDGET)

static void sval_inset_measure(GtkWidget* widget, GtkOrientation orientation,
                               int for_size, int* minimum, int* natural,
                               int* minimum_baseline, int* natural_baseline) {
  GtkWidget* view = gtk_widget_get_first_child(widget);
  const int around = 2 * SVAL_INSET(widget)->room;
  if (view) {
    gtk_widget_measure(view, orientation, -1, minimum, natural, NULL, NULL);
    *minimum = MAX(*minimum - around, 0);
    *natural = MAX(*natural - around, 0);
  }
}

static void sval_inset_size_allocate(GtkWidget* widget, int width, int height,
                                     int baseline) {
  GtkWidget* view = gtk_widget_get_first_child(widget);
  const int room = SVAL_INSET(widget)->room;
  if (view) {
    gtk_widget_allocate(
        view, width + 2 * room, height + 2 * room, -1,
        gsk_transform_translate(NULL, &GRAPHENE_POINT_INIT(-room, -room)));
  }
}

static void sval_inset_dispose(GObject* object) {
  GtkWidget* view = gtk_widget_get_first_child(GTK_WIDGET(object));
  if (view) {
    gtk_widget_unparent(view);
  }
  G_OBJECT_CLASS(sval_inset_parent_class)->dispose(object);
}

static void sval_inset_class_init(SvalInsetClass* klass) {
  GTK_WIDGET_CLASS(klass)->measure = sval_inset_measure;
  GTK_WIDGET_CLASS(klass)->size_allocate = sval_inset_size_allocate;
  G_OBJECT_CLASS(klass)->dispose = sval_inset_dispose;
}

static void sval_inset_init(SvalInset* self) {}

/* GTK takes the size of a popover's shadow from its style alone. */
static void set_room(GtkWidget* popover, int room) {
  static GHashTable* styled;
  SvalInset* inset = SVAL_INSET(gtk_popover_get_child(GTK_POPOVER(popover)));
  if (inset->room == room) {
    return;
  }
  g_autofree char* old = g_strdup_printf("room-%d", inset->room);
  g_autofree char* name = g_strdup_printf("room-%d", room);
  inset->room = room;
  if (!styled) {
    styled = g_hash_table_new(NULL, NULL);
  }
  if (room && g_hash_table_add(styled, GINT_TO_POINTER(room))) {
    g_autofree char* rule = g_strdup_printf(
        "popover.sval.%s > contents { box-shadow: 0 0 0 %dpx transparent; }",
        name, room);
    g_autoptr(GtkCssProvider) provider = gtk_css_provider_new();
    gtk_css_provider_load_from_string(provider, rule);
    gtk_style_context_add_provider_for_display(
        gtk_widget_get_display(popover), GTK_STYLE_PROVIDER(provider),
        GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  }
  gtk_widget_remove_css_class(popover, old);
  gtk_widget_add_css_class(popover, name);
  gtk_widget_queue_resize(GTK_WIDGET(inset));
}

static void on_dismissed(GtkWidget* popover, SvalView* view) {
  send_simple(MSG_DISMISS, view);
}

static void show_popup(const Msg* m) {
  SvalView* window = find_view(m->parent);
  if (!window) {
    return;
  }
  SvalView* view = find_view(m->view);
  if (!view) {
    GtkWidget* popover = gtk_popover_new();
    gtk_widget_add_css_class(popover, "sval");
    gtk_popover_set_has_arrow(GTK_POPOVER(popover), FALSE);
    /* With a grab, GTK would close it on a press the engine must see. */
    gtk_popover_set_autohide(GTK_POPOVER(popover), FALSE);
    gtk_popover_set_position(GTK_POPOVER(popover), GTK_POS_BOTTOM);
    gtk_widget_set_halign(popover, GTK_ALIGN_START);
    gtk_widget_set_focusable(popover, FALSE);
    view = view_new(m->view, popover, TRUE);
    GtkWidget* inset = g_object_new(SVAL_TYPE_INSET, NULL);
    gtk_widget_set_parent(GTK_WIDGET(view), inset);
    gtk_popover_set_child(GTK_POPOVER(popover), inset);
    /* The popover cuts its content off at its own edge, short of the room. */
    gtk_widget_set_overflow(gtk_widget_get_parent(inset), GTK_OVERFLOW_VISIBLE);
    gtk_widget_set_parent(popover, GTK_WIDGET(window));
    g_signal_connect(popover, "closed", G_CALLBACK(on_dismissed), view);
  }
  view->scale = m->scale;
  gtk_widget_set_size_request(GTK_WIDGET(view), m->width, m->height);
  if (!GTK_IS_POPOVER(view->holder)) {
    return; /* A drag carries it. */
  }
  const int room =
      CLAMP(m->count, 0, MAX(MIN(m->width, m->height) - 1, 0) / 2);
  set_room(view->holder, room);
  gtk_popover_set_pointing_to(
      GTK_POPOVER(view->holder),
      &(GdkRectangle){(int)(m->x + room + 0.5),
                      (int)(m->y + room + 0.5) - 1, 1, 1});
  gtk_popover_popup(GTK_POPOVER(view->holder));
}

static void hide(SvalView* view) {
  GtkWidget* holder = view->holder;
  if (view->popup) {
    if (GTK_IS_POPOVER(holder)) {
      g_signal_handlers_disconnect_by_func(holder, on_dismissed, view);
      gtk_widget_unparent(holder);
    } else {
      gtk_drag_icon_set_child(GTK_DRAG_ICON(holder), NULL);
    }
    return;
  }
  /* Its popups go with it. */
  GHashTableIter i;
  gpointer value;
  g_autoptr(GPtrArray) popups = g_ptr_array_new();
  g_hash_table_iter_init(&i, views);
  while (g_hash_table_iter_next(&i, NULL, &value)) {
    SvalView* v = value;
    if (v->popup &&
        gtk_widget_get_parent(v->holder) == GTK_WIDGET(view)) {
      g_ptr_array_add(popups, v->holder);
    }
  }
  for (guint n = 0; n < popups->len; n++) {
    gtk_widget_unparent(g_ptr_array_index(popups, n));
  }
  gtk_window_destroy(GTK_WINDOW(holder));
}

static GskPath* read_outline(int fd) {
  g_autoptr(GMappedFile) file = g_mapped_file_new_from_fd(fd, FALSE, NULL);
  if (!file) {
    return NULL;
  }
  const float* at = (const float*)g_mapped_file_get_contents(file);
  gsize left = g_mapped_file_get_length(file) / sizeof(float);
  g_autoptr(GskPathBuilder) path = gsk_path_builder_new();
  while (left > 0 && at[0] >= 0 && at[0] <= (left - 1) / 2) {
    const gsize points = (gsize)at[0];
    for (gsize i = 0; i < points; i++) {
      (i ? gsk_path_builder_line_to
         : gsk_path_builder_move_to)(path, at[1 + 2 * i], at[2 + 2 * i]);
    }
    if (points) {
      gsk_path_builder_close(path);
    }
    at += 1 + 2 * points;
    left -= 1 + 2 * points;
  }
  return gsk_path_builder_to_path(path);
}

static void set_blur(SvalView* view, const Msg* m, int fd) {
  /* The engine may ask on a GTK that can't. */
  view->blur = m->down && push_copy && append_paste;
  g_clear_pointer(&view->blur_node, gsk_render_node_unref);
  g_clear_pointer(&view->blur_outline, gsk_path_unref);
  if (fd >= 0) {
    view->blur_outline = read_outline(fd);
  }
  gsk_rounded_rect_init_from_rect(
      &view->blur_area, &GRAPHENE_RECT_INIT(m->x, m->y, m->width, m->height),
      m->scale);
  gtk_widget_queue_draw(GTK_WIDGET(view));
}

/* The engine names the parts as it lays the window out, ahead of the picture
 * they are in. A part named too early shows black where the desktop leaves out
 * what is behind it, so only what the engine takes back changes at once. */
static void take_opaque(SvalView* view, int fd) {
  g_autoptr(GMappedFile) file =
      fd >= 0 ? g_mapped_file_new_from_fd(fd, FALSE, NULL) : NULL;
  cairo_region_t* next = cairo_region_create();
  if (file) {
    const OpaqueRect* rects =
        (const OpaqueRect*)g_mapped_file_get_contents(file);
    const gsize count = g_mapped_file_get_length(file) / sizeof(OpaqueRect);
    for (gsize n = 0; n < count; n++) {
      cairo_region_union_rectangle(
          next, &(cairo_rectangle_int_t){rects[n].x, rects[n].y,
                                         rects[n].width, rects[n].height});
    }
  }
  if (view->opaque) {
    cairo_region_intersect(view->opaque, next);
  }
  g_clear_pointer(&view->opaque_next, cairo_region_destroy);
  view->opaque_next = next;
  view->opaque_frames = OPAQUE_FRAMES;
  wait_for_opaque(view);
  g_clear_pointer(&view->blur_node, gsk_render_node_unref);
  gtk_widget_queue_draw(GTK_WIDGET(view));
}

/* ---- the clipboards, whose data crosses the socket as files in memory */

static GPtrArray* added[CLIPBOARDS]; /* GdkContentProvider, waiting for use */
static GdkDrop* dropping; /* the drag over one of the windows */

static GdkClipboard* clipboard(uint32_t code) {
  GdkDisplay* display = gdk_display_get_default();
  return code == CLIPBOARD_SELECTION ? gdk_display_get_primary_clipboard(display)
                                     : gdk_display_get_clipboard(display);
}

static int memory_file(const void* data, gsize size) {
  const int fd = memfd_create("sval-clipboard", MFD_CLOEXEC);
  const char* at = data;
  while (fd >= 0 && size) {
    const ssize_t n = write(fd, at, size);
    if (n <= 0) {
      close(fd);
      return -1;
    }
    at += n;
    size -= n;
  }
  return fd;
}

static void clipboard_add(const Msg* m, int fd) {
  g_autoptr(GMappedFile) file = g_mapped_file_new_from_fd(fd, FALSE, NULL);
  if (m->code >= CLIPBOARDS || !file) {
    return;
  }
  if (!added[m->code]) {
    added[m->code] = g_ptr_array_new();
  }
  g_autoptr(GBytes) bytes = g_mapped_file_get_bytes(file);
  g_ptr_array_add(added[m->code],
                  gdk_content_provider_new_for_bytes(m->text, bytes));
  /* GTK writes a picture in each format it knows, for who asks for one. */
  g_autoptr(GdkTexture) picture =
      g_str_equal(m->text, "image/png")
          ? gdk_texture_new_from_bytes(bytes, NULL)
          : NULL;
  if (picture) {
    g_ptr_array_add(added[m->code],
                    gdk_content_provider_new_typed(GDK_TYPE_TEXTURE, picture));
  }
}

/* Only compared with, never used. */
static GdkContentProvider* engine_content[CLIPBOARDS];

static void clipboard_set(uint32_t code) {
  if (code > CLIPBOARD_SELECTION) {
    return;
  }
  GPtrArray* providers = g_steal_pointer(&added[code]);
  if (!providers) {
    /* What another application put there is not the engine's to clear. */
    if (gdk_clipboard_is_local(clipboard(code))) {
      gdk_clipboard_set_content(clipboard(code), NULL);
    }
    return;
  }
  g_autoptr(GdkContentProvider) all = gdk_content_provider_new_union(
      (GdkContentProvider**)providers->pdata, providers->len);
  g_ptr_array_unref(providers);
  engine_content[code] = all;
  gdk_clipboard_set_content(clipboard(code), all);
}

static void answer_read(gpointer id, GBytes* bytes) {
  Msg m = {.type = MSG_CLIPBOARD_DATA, .count = GPOINTER_TO_INT(id)};
  const int fd = bytes ? memory_file(g_bytes_get_data(bytes, NULL),
                                     g_bytes_get_size(bytes))
                       : -1;
  msg_send(sock, &m, fd);
  if (fd >= 0) {
    close(fd);
  }
}

static void on_clipboard_copied(GObject* out, GAsyncResult* result,
                                gpointer id) {
  if (g_output_stream_splice_finish(G_OUTPUT_STREAM(out), result, NULL) < 0) {
    answer_read(id, NULL);
    return;
  }
  g_autoptr(GBytes) bytes =
      g_memory_output_stream_steal_as_bytes(G_MEMORY_OUTPUT_STREAM(out));
  answer_read(id, bytes);
}

static void on_clipboard_stream(GObject* source, GAsyncResult* result,
                                gpointer id) {
  g_autoptr(GInputStream) in =
      GDK_IS_DROP(source)
          ? gdk_drop_read_finish(GDK_DROP(source), result, NULL, NULL)
          : gdk_clipboard_read_finish(GDK_CLIPBOARD(source), result, NULL, NULL);
  if (!in) {
    answer_read(id, NULL);
    return;
  }
  g_autoptr(GOutputStream) out = g_memory_output_stream_new_resizable();
  g_output_stream_splice_async(out, in,
                               G_OUTPUT_STREAM_SPLICE_CLOSE_SOURCE |
                                   G_OUTPUT_STREAM_SPLICE_CLOSE_TARGET,
                               G_PRIORITY_DEFAULT, NULL, on_clipboard_copied,
                               id);
}

static void clipboard_read(const Msg* m) {
  g_auto(GStrv) types = g_strsplit(m->text, "\n", -1);
  if (m->code == CLIPBOARD_DRAG) {
    if (dropping) {
      gdk_drop_read_async(dropping, (const char**)types, G_PRIORITY_DEFAULT,
                          NULL, on_clipboard_stream, GINT_TO_POINTER(m->count));
    } else {
      answer_read(GINT_TO_POINTER(m->count), NULL);
    }
    return;
  }
  gdk_clipboard_read_async(clipboard(m->code), (const char**)types,
                           G_PRIORITY_DEFAULT, NULL, on_clipboard_stream,
                           GINT_TO_POINTER(m->count));
}

static void send_offer(uint32_t code, GdkContentFormats* formats) {
  gsize n = 0;
  const char* const* types = gdk_content_formats_get_mime_types(formats, &n);
  g_autoptr(GString) list = g_string_new(NULL);
  for (gsize i = 0; i < n; i++) {
    g_string_append_printf(list, "%s\n", types[i]);
  }
  Msg m = {.type = MSG_CLIPBOARD_OFFER, .code = code};
  const int fd = memory_file(list->str, list->len);
  msg_send(sock, &m, fd);
  if (fd >= 0) {
    close(fd);
  }
}

static void on_clipboard_changed(GdkClipboard* from, gpointer code) {
  /* The engine knows what it set. A dialog's copy is news to it. */
  GdkContentProvider* content = gdk_clipboard_get_content(from);
  if (!content || content != engine_content[GPOINTER_TO_UINT(code)]) {
    g_autoptr(GdkContentFormats) formats =
        gdk_content_formats_union_serialize_mime_types(
            gdk_content_formats_ref(gdk_clipboard_get_formats(from)));
    send_offer(GPOINTER_TO_UINT(code), formats);
  }
}

/* ---- dragging things out of the windows and into them */

/* A drag can outlast the window it began in, so nothing here needs one. */
static void end_drag(GdkDrag* drag, gboolean success, gboolean cancelled) {
  Msg m = {.type = MSG_DRAG_DONE,
           .code = success ? gdk_drag_get_selected_action(drag) : 0,
           .down = cancelled};
  msg_send(sock, &m, -1);
  gdk_drag_drop_done(drag, success);
  g_object_unref(drag);
}

static void on_drag_finished(GdkDrag* drag, gpointer data) {
  end_drag(drag, TRUE, FALSE);
}

static void on_drag_cancel(GdkDrag* drag, GdkDragCancelReason reason,
                           gpointer data) {
  end_drag(drag, FALSE, reason == GDK_DRAG_CANCEL_USER_CANCELLED);
}

static void start_drag(SvalView* view, const Msg* m, int fd) {
  GPtrArray* providers = g_steal_pointer(&added[CLIPBOARD_DRAG]);
  GdkDrag* drag = NULL;
  if (providers && view->press_device) {
    g_autoptr(GdkContentProvider) all = gdk_content_provider_new_union(
        (GdkContentProvider**)providers->pdata, providers->len);
    GtkNative* native = gtk_widget_get_native(GTK_WIDGET(view));
    drag = gdk_drag_begin(gtk_native_get_surface(native), view->press_device,
                          all, m->code, 0, 0);
  }
  if (providers) {
    g_ptr_array_unref(providers);
  }
  if (!drag) {
    msg_send(sock, &(Msg){.type = MSG_DRAG_DONE}, -1);
    return;
  }
  /* The desktop takes the pointer from here, and no release follows. The
   * engine ends the press itself. */
  view->press_moves = FALSE;
  view->buttons = 0;
  g_signal_connect(drag, "dnd-finished", G_CALLBACK(on_drag_finished), NULL);
  g_signal_connect(drag, "cancel", G_CALLBACK(on_drag_cancel), NULL);
  SvalView* picture_view = find_view(m->parent);
  if (picture_view && GTK_IS_POPOVER(picture_view->holder)) {
    GtkWidget* popover = picture_view->holder;
    g_object_ref(picture_view);
    g_signal_handlers_disconnect_by_func(popover, on_dismissed, picture_view);
    gtk_widget_unparent(GTK_WIDGET(picture_view));
    gtk_widget_unparent(popover);
    picture_view->holder = gtk_drag_icon_get_for_drag(drag);
    gtk_drag_icon_set_child(GTK_DRAG_ICON(picture_view->holder),
                            GTK_WIDGET(picture_view));
    gdk_drag_set_hotspot(drag, (int)(m->x / m->scale), (int)(m->y / m->scale));
    g_object_unref(picture_view);
    return;
  }
  g_autoptr(GMappedFile) file =
      fd >= 0 ? g_mapped_file_new_from_fd(fd, FALSE, NULL) : NULL;
  if (!file || m->width <= 0 || m->height <= 0 ||
      g_mapped_file_get_length(file) < (gsize)m->width * 4 * m->height) {
    return;
  }
  g_autoptr(GBytes) bytes = g_mapped_file_get_bytes(file);
  g_autoptr(GdkTexture) texture =
      gdk_memory_texture_new(m->width, m->height, GDK_MEMORY_B8G8R8A8_PREMULTIPLIED,
                             bytes, (gsize)m->width * 4);
  /* At its size in logical pixels, whatever the display's scale. */
  g_autoptr(GtkSnapshot) snapshot = gtk_snapshot_new();
  const graphene_size_t size = {m->width / m->scale, m->height / m->scale};
  gtk_snapshot_append_texture(
      snapshot, texture, &GRAPHENE_RECT_INIT(0, 0, size.width, size.height));
  g_autoptr(GdkPaintable) picture =
      gtk_snapshot_to_paintable(snapshot, &size);
  gtk_drag_icon_set_from_paintable(drag, picture, (int)(m->x / m->scale),
                                   (int)(m->y / m->scale));
}

static void send_drag(uint32_t type, SvalView* self, GdkDrop* drop, double x,
                      double y, gboolean enters) {
  GdkDevice* device = gdk_drop_get_device(drop);
  Msg m = {.type = type,
           .view = self->id,
           .x = x,
           .y = y,
           .code = gdk_drop_get_actions(drop),
           .state = to_state(gdk_device_get_modifier_state(
               gdk_seat_get_keyboard(gdk_device_get_seat(device))
                   ? gdk_seat_get_keyboard(gdk_device_get_seat(device))
                   : device)),
           .count = gdk_drop_get_drag(drop) != NULL,
           .down = enters};
  msg_send(sock, &m, -1);
}

static gboolean on_drop_accept(GtkDropTargetAsync* t, GdkDrop* drop,
                               SvalView* self) {
  return TRUE; /* The engine says what it takes, as the drag moves. */
}

static GdkDragAction on_drop_enter(GtkDropTargetAsync* t, GdkDrop* drop,
                                   double x, double y, SvalView* self) {
  if (dropping != drop) {
    g_set_object(&dropping, drop);
    send_offer(CLIPBOARD_DRAG, gdk_drop_get_formats(drop));
  }
  self->drop_action = 0;
  self->dropped = FALSE;
  send_drag(MSG_DRAG_MOTION, self, drop, x, y, TRUE);
  return 0;
}

static GdkDragAction on_drop_motion(GtkDropTargetAsync* t, GdkDrop* drop,
                                    double x, double y, SvalView* self) {
  send_drag(MSG_DRAG_MOTION, self, drop, x, y, FALSE);
  return self->drop_action;
}

static void on_drop_leave(GtkDropTargetAsync* t, GdkDrop* drop,
                          SvalView* self) {
  if (!self->dropped) {
    send_simple(MSG_DRAG_LEAVE, self);
  }
}

static gboolean on_drop(GtkDropTargetAsync* t, GdkDrop* drop, double x,
                        double y, SvalView* self) {
  self->dropped = TRUE;
  send_drag(MSG_DRAG_DROP, self, drop, x, y, FALSE);
  return TRUE;
}

static void take_drops(SvalView* self) {
  GtkDropTargetAsync* t = gtk_drop_target_async_new(
      NULL, GDK_ACTION_COPY | GDK_ACTION_MOVE | GDK_ACTION_LINK);
  g_signal_connect(t, "accept", G_CALLBACK(on_drop_accept), self);
  g_signal_connect(t, "drag-enter", G_CALLBACK(on_drop_enter), self);
  g_signal_connect(t, "drag-motion", G_CALLBACK(on_drop_motion), self);
  g_signal_connect(t, "drag-leave", G_CALLBACK(on_drop_leave), self);
  g_signal_connect(t, "drop", G_CALLBACK(on_drop), self);
  gtk_widget_add_controller(GTK_WIDGET(self), GTK_EVENT_CONTROLLER(t));
}

static void set_drop_status(SvalView* view, uint32_t action) {
  view->drop_action = action;
  if (dropping) {
    gdk_drop_status(dropping, action, action);
  }
}

static void finish_drop(uint32_t action) {
  g_autoptr(GdkDrop) drop = g_steal_pointer(&dropping);
  if (drop) {
    gdk_drop_finish(drop, action);
  }
}

/* ---- the desktop's look */

/* What the desktop portal numbers the look. GTK reads it from version 4.20,
 * so it is read here for every version alike. */
enum { SCHEME_DARK = 1, SCHEME_LIGHT = 2, CONTRAST_MORE = 1 };

static GDBusProxy* portal;

static GVariant* appearance_value(const char* key) {
  g_autoptr(GVariant) answer =
      portal ? g_dbus_proxy_call_sync(
                   portal, "Read",
                   g_variant_new("(ss)", "org.freedesktop.appearance", key),
                   G_DBUS_CALL_FLAGS_NONE, 500, NULL, NULL)
             : NULL;
  if (!answer) {
    return NULL;
  }
  /* The value comes in a variant in a variant. */
  GVariant* value = g_variant_get_child_value(answer, 0);
  while (g_variant_is_of_type(value, G_VARIANT_TYPE_VARIANT)) {
    GVariant* inner = g_variant_get_variant(value);
    g_variant_unref(value);
    value = inner;
  }
  return value;
}

static int appearance(const char* key) {
  g_autoptr(GVariant) value = appearance_value(key);
  return value && g_variant_is_of_type(value, G_VARIANT_TYPE_UINT32)
             ? (int)g_variant_get_uint32(value)
             : 0;
}

static int32_t accent_color(void) {
  g_autoptr(GVariant) value = appearance_value("accent-color");
  if (!value || !g_variant_is_of_type(value, G_VARIANT_TYPE("(ddd)"))) {
    return -1;
  }
  double c[3];
  g_variant_get(value, "(ddd)", &c[0], &c[1], &c[2]);
  int32_t color = 0;
  for (int i = 0; i < 3; i++) {
    /* Outside 0 to 1 the user has chosen none. */
    if (c[i] < 0 || c[i] > 1) {
      return -1;
    }
    color = color << 8 | (int32_t)(c[i] * 255 + 0.5);
  }
  return color;
}

static int32_t click_action(GtkSettings* settings, const char* name) {
  g_autofree char* action = NULL;
  g_object_get(settings, name, &action, NULL);
  return !action                                ? CLICK_NOTHING
         : strstr(action, "maximize")           ? CLICK_MAXIMIZE
         /* Wayland has no way to send a window behind the others. */
         : g_str_equal(action, "minimize") ||
                 g_str_equal(action, "lower")   ? CLICK_MINIMIZE
         : g_str_equal(action, "menu")          ? CLICK_MENU
                                                : CLICK_NOTHING;
}

static LookInfo look_info(GtkSettings* settings,
                          const PangoFontDescription* font) {
  gboolean blink;
  int time, timeout, drag, antialias, hinting;
  g_autofree char* style = NULL;
  g_autofree char* order = NULL;
  g_object_get(settings, "gtk-cursor-blink", &blink, "gtk-cursor-blink-time",
               &time, "gtk-cursor-blink-timeout", &timeout,
               "gtk-dnd-drag-threshold", &drag, "gtk-xft-antialias",
               &antialias, "gtk-xft-hinting", &hinting, "gtk-xft-hintstyle",
               &style, "gtk-xft-rgba", &order, NULL);
  static const char* const styles[] = {"hintnone", "hintslight", "hintmedium",
                                       "hintfull"};
  static const char* const orders[] = {"none", "rgb", "bgr", "vrgb", "vbgr"};
  LookInfo look = {.blink_time = blink && timeout ? time : 0,
                   .blink_timeout = timeout,
                   .drag_threshold = drag,
                   .double_click =
                       click_action(settings, "gtk-titlebar-double-click"),
                   .middle_click =
                       click_action(settings, "gtk-titlebar-middle-click"),
                   .antialias = antialias,
                   .hinting = hinting,
                   .hint_style = -1,
                   .subpixel = -1,
                   .font_weight = pango_font_description_get_weight(font),
                   .accent = accent_color()};
  for (int i = 0; i < (int)G_N_ELEMENTS(styles); i++) {
    look.hint_style = g_strcmp0(style, styles[i]) == 0 ? i : look.hint_style;
  }
  for (int i = 0; i < (int)G_N_ELEMENTS(orders); i++) {
    look.subpixel = g_strcmp0(order, orders[i]) == 0 ? i : look.subpixel;
  }
  return look;
}

static void send_look(void);

static void on_portal(GDBusProxy* from, const char* sender, const char* signal,
                      GVariant* fields, gpointer data) {
  const char* group = NULL;
  if (g_str_equal(signal, "SettingChanged")) {
    g_variant_get_child(fields, 0, "&s", &group);
  }
  if (g_strcmp0(group, "org.freedesktop.appearance") == 0) {
    send_look();
  }
}

static void send_look(void) {
  GtkSettings* settings = gtk_settings_get_default();
  GdkDisplay* display = gdk_display_get_default();
  g_autofree char* font = NULL;
  g_autofree char* layout = NULL;
  g_autofree char* icons = NULL;
  int dpi = 0;
  gboolean prefer_dark, animations, overlay;
  g_object_get(settings, "gtk-font-name", &font, "gtk-decoration-layout",
               &layout, "gtk-icon-theme-name", &icons, "gtk-xft-dpi", &dpi,
               "gtk-application-prefer-dark-theme", &prefer_dark,
               "gtk-enable-animations", &animations, "gtk-overlay-scrolling",
               &overlay, NULL);
  const int scheme = appearance("color-scheme");
  const int contrast = appearance("contrast");
  Msg m = {.type = MSG_LOOK, .width = -1, .height = -1, .x = 1.0, .count = -1};
  if (dpi > 0) {
    m.x = dpi / 1024.0 / 96.0;
  }
  PangoFontDescription* desc =
      pango_font_description_from_string(font ? font : "sans 11");
  const char* family = pango_font_description_get_family(desc);
  g_snprintf(m.text, sizeof m.text, "%s\n%s", family ? family : "sans-serif",
             icons ? icons : "");
  m.y = pango_font_description_get_size(desc) / (double)PANGO_SCALE;
  if (!pango_font_description_get_size_is_absolute(desc)) {
    m.y *= 96.0 / 72.0;
  }
  m.look = look_info(settings, desc);
  pango_font_description_free(desc);

  /* "icon:minimize,maximize,close": what is before the colon comes first. */
  const char* colon = layout ? strchr(layout, ':') : NULL;
  const char* close_button = layout ? strstr(layout, "close") : NULL;
  g_auto(GStrv) names = g_strsplit_set(layout ? layout : "", ":,", -1);
  int place = 0;
  for (char** name = names; *name; name++) {
    if (g_str_equal(*name, "minimize")) {
      m.width = place++;
    } else if (g_str_equal(*name, "maximize")) {
      m.height = place++;
    } else if (g_str_equal(*name, "close")) {
      m.count = place++;
    }
  }
  const gboolean dark = scheme == SCHEME_DARK ||
                        (scheme != SCHEME_LIGHT &&
                         prefer_dark);
  const gboolean blur = push_copy && append_paste &&
                        GDK_IS_WAYLAND_DISPLAY(display) &&
                        gdk_wayland_display_query_registry(
                            display, "ext_background_effect_manager_v1");
  m.state =
      (dark ? LOOK_DARK : 0) |
      (contrast == CONTRAST_MORE ? LOOK_MORE_CONTRAST : 0) |
      (animations ? 0 : LOOK_LESS_MOTION) |
      (close_button && colon && close_button < colon ? LOOK_BUTTONS_FIRST
                                                     : 0) |
      (overlay ? LOOK_OVERLAY_SCROLLBARS : 0) | (blur ? LOOK_BLUR : 0) |
      (gdk_seat_get_capabilities(gdk_display_get_default_seat(display)) &
               GDK_SEAT_CAPABILITY_TOUCH
           ? LOOK_TOUCH
           : 0);
  static Msg last;
  if (memcmp(&m, &last, sizeof m) != 0) {
    last = m;
    msg_send(sock, &m, -1);
  }
}

/* ---- the desktop's dialogs */

typedef struct {
  int32_t id;
  GtkWindow* over;
  gulong gone; /* the handler on it */
  gpointer dialog;
} Question;

/* Answers once, with a floating a{sv} or NULL, and puts the dialog away. */
static void answer(Question* q, GVariant* fields) {
  Msg m = {.type = MSG_DIALOG_DONE, .count = q->id};
  int fd = -1;
  if (fields) {
    g_variant_ref_sink(fields);
    fd = memory_file(g_variant_get_data(fields), g_variant_get_size(fields));
    g_variant_unref(fields);
  }
  msg_send(sock, &m, fd);
  if (fd >= 0) {
    close(fd);
  }
  if (q->over) {
    if (q->gone) {
      g_signal_handler_disconnect(q->over, q->gone);
    }
    g_object_unref(q->over);
  }
  if (q->dialog) {
    g_signal_handlers_disconnect_by_data(q->dialog, q);
    if (GTK_IS_WINDOW(q->dialog)) {
      gtk_window_destroy(GTK_WINDOW(q->dialog));
    } else {
      g_object_unref(q->dialog);
    }
  }
  g_free(q);
}

static void on_window_gone(GtkWidget* over, Question* q) {
  answer(q, NULL);
}

static const char* text_of(GVariant* fields, const char* key) {
  const char* text = NULL;
  return g_variant_lookup(fields, key, "&s", &text) && *text ? text : NULL;
}

static int32_t number_of(GVariant* fields, const char* key) {
  int32_t number = 0;
  g_variant_lookup(fields, key, "i", &number);
  return number;
}

G_GNUC_BEGIN_IGNORE_DEPRECATIONS

static void on_files(GtkNativeDialog* dialog, int response, Question* q) {
  if (response != GTK_RESPONSE_ACCEPT) {
    answer(q, NULL);
    return;
  }
  GtkFileChooser* chooser = GTK_FILE_CHOOSER(dialog);
  GVariantBuilder fields, addresses;
  g_variant_builder_init(&addresses, G_VARIANT_TYPE("as"));
  g_autoptr(GListModel) files = gtk_file_chooser_get_files(chooser);
  for (guint i = 0; i < g_list_model_get_n_items(files); i++) {
    g_autoptr(GFile) file = g_list_model_get_item(files, i);
    g_autofree char* address = g_file_get_uri(file);
    g_variant_builder_add(&addresses, "s", address);
  }
  g_variant_builder_init(&fields, G_VARIANT_TYPE_VARDICT);
  g_variant_builder_add(&fields, "{sv}", "addresses",
                        g_variant_builder_end(&addresses));
  GtkFileFilter* chosen = gtk_file_chooser_get_filter(chooser);
  gpointer place =
      chosen ? g_object_get_data(G_OBJECT(chosen), "sval-place") : NULL;
  if (place) {
    g_variant_builder_add(&fields, "{sv}", "filter",
                          g_variant_new_int32(GPOINTER_TO_INT(place) - 1));
  }
  answer(q, g_variant_builder_end(&fields));
}

static GtkFileFilter* make_filter(const char* name, const char* patterns) {
  GtkFileFilter* filter = gtk_file_filter_new();
  gtk_file_filter_set_name(filter, name);
  g_auto(GStrv) each = g_strsplit(patterns, ";", -1);
  for (char** p = each; *p; p++) {
    const char* pattern = g_strstrip(*p);
    /* A suffix matches in capitals too, as a pattern does not. */
    if (g_str_has_prefix(pattern, "*.") && pattern[2] &&
        !strpbrk(pattern + 2, "*?[")) {
      gtk_file_filter_add_suffix(filter, pattern + 2);
    } else if (*pattern) {
      gtk_file_filter_add_pattern(filter, pattern);
    }
  }
  return filter;
}

static void ask_files(Question* q, GVariant* fields) {
  const gboolean save = number_of(fields, "save");
  GtkFileChooserNative* dialog = gtk_file_chooser_native_new(
      text_of(fields, "title"), q->over,
      save                           ? GTK_FILE_CHOOSER_ACTION_SAVE
      : number_of(fields, "folders") ? GTK_FILE_CHOOSER_ACTION_SELECT_FOLDER
                                     : GTK_FILE_CHOOSER_ACTION_OPEN,
      text_of(fields, "accept"), NULL);
  GtkFileChooser* chooser = GTK_FILE_CHOOSER(dialog);
  q->dialog = dialog;
  gtk_native_dialog_set_modal(GTK_NATIVE_DIALOG(dialog), TRUE);
  gtk_file_chooser_set_select_multiple(chooser, number_of(fields, "multiple"));
  g_autoptr(GVariantIter) filters = NULL;
  if (g_variant_lookup(fields, "filters", "a(ss)", &filters)) {
    const char *name, *patterns;
    for (int i = 0; g_variant_iter_next(filters, "(&s&s)", &name, &patterns);
         i++) {
      g_autoptr(GtkFileFilter) filter = make_filter(name, patterns);
      g_object_set_data(G_OBJECT(filter), "sval-place", GINT_TO_POINTER(i + 1));
      gtk_file_chooser_add_filter(chooser, filter);
      if (i == number_of(fields, "filter")) {
        gtk_file_chooser_set_filter(chooser, filter);
      }
    }
  }
  const char* path;
  if (g_variant_lookup(fields, "folder", "^&ay", &path)) {
    g_autoptr(GFile) folder = g_file_new_for_path(path);
    gtk_file_chooser_set_current_folder(chooser, folder, NULL);
  }
  if (g_variant_lookup(fields, "file", "^&ay", &path)) {
    g_autoptr(GFile) file = g_file_new_for_path(path);
    gtk_file_chooser_set_file(chooser, file, NULL);
  }
  if (save && text_of(fields, "name")) {
    gtk_file_chooser_set_current_name(chooser, text_of(fields, "name"));
  }
  g_signal_connect(dialog, "response", G_CALLBACK(on_files), q);
  gtk_native_dialog_show(GTK_NATIVE_DIALOG(dialog));
}

static GdkRGBA to_color(guint32 packed) {
  return (GdkRGBA){(packed >> 16 & 0xff) / 255.0f, (packed >> 8 & 0xff) / 255.0f,
                   (packed & 0xff) / 255.0f, 1.0f};
}

static void on_color(GtkDialog* dialog, int response, Question* q) {
  if (response != GTK_RESPONSE_OK) {
    answer(q, NULL);
    return;
  }
  GdkRGBA c;
  gtk_color_chooser_get_rgba(GTK_COLOR_CHOOSER(dialog), &c);
  const guint32 packed = (guint32)(c.red * 255 + 0.5) << 16 |
                         (guint32)(c.green * 255 + 0.5) << 8 |
                         (guint32)(c.blue * 255 + 0.5);
  answer(q, g_variant_new_parsed("{'color': <%u>}", packed));
}

static void ask_color(Question* q, GVariant* fields) {
  GtkWidget* dialog =
      gtk_color_chooser_dialog_new(text_of(fields, "title"), q->over);
  GtkColorChooser* chooser = GTK_COLOR_CHOOSER(dialog);
  q->dialog = dialog;
  gtk_color_chooser_set_use_alpha(chooser, FALSE);
  g_autoptr(GVariantIter) palette = NULL;
  guint32 packed;
  /* Each color set is kept among the custom ones, and the last is chosen. */
  if (g_variant_lookup(fields, "palette", "au", &palette)) {
    while (g_variant_iter_next(palette, "u", &packed)) {
      const GdkRGBA color = to_color(packed);
      gtk_color_chooser_set_rgba(chooser, &color);
    }
  }
  if (g_variant_lookup(fields, "color", "u", &packed)) {
    const GdkRGBA color = to_color(packed);
    gtk_color_chooser_set_rgba(chooser, &color);
  }
  g_signal_connect(dialog, "response", G_CALLBACK(on_color), q);
}

static void on_app(GtkDialog* dialog, int response, Question* q) {
  g_autoptr(GAppInfo) chosen =
      response == GTK_RESPONSE_OK
          ? gtk_app_chooser_get_app_info(GTK_APP_CHOOSER(dialog))
          : NULL;
  const char* id = chosen ? g_app_info_get_id(chosen) : NULL;
  answer(q, id ? g_variant_new_parsed("{'app': <%s>}", id) : NULL);
}

static void ask_app(Question* q, GVariant* fields) {
  const char* type = text_of(fields, "type");
  GtkWidget* dialog = gtk_app_chooser_dialog_new_for_content_type(
      q->over, 0, type ? type : "application/octet-stream");
  q->dialog = dialog;
  if (text_of(fields, "title")) {
    gtk_app_chooser_dialog_set_heading(GTK_APP_CHOOSER_DIALOG(dialog),
                                       text_of(fields, "title"));
  }
  g_signal_connect(dialog, "response", G_CALLBACK(on_app), q);
}

G_GNUC_END_IGNORE_DEPRECATIONS

static void on_print(GtkDialog* dialog, int response, Question* q) {
  if (response != GTK_RESPONSE_OK) {
    answer(q, NULL);
    return;
  }
  GtkPrintUnixDialog* print = GTK_PRINT_UNIX_DIALOG(dialog);
  g_autoptr(GtkPrintSettings) settings =
      gtk_print_unix_dialog_get_settings(print);
  GtkPrinter* printer = gtk_print_unix_dialog_get_selected_printer(print);
  if (printer) {
    gtk_print_settings_set_printer(settings, gtk_printer_get_name(printer));
  }
  g_autoptr(GKeyFile) file = g_key_file_new();
  gtk_print_settings_to_key_file(settings, file, NULL);
  gtk_page_setup_to_key_file(gtk_print_unix_dialog_get_page_setup(print), file,
                             NULL);
  g_autofree char* text = g_key_file_to_data(file, NULL, NULL);
  answer(q, g_variant_new_parsed("{'setup': <%s>}", text));
}

/* The desktop portal's print dialog may leave out which printer was picked,
 * as KDE's does, and the engine prints to it by name. */
static void ask_print(Question* q, GVariant* fields) {
  GtkWidget* dialog = gtk_print_unix_dialog_new(NULL, q->over);
  GtkPrintUnixDialog* print = GTK_PRINT_UNIX_DIALOG(dialog);
  q->dialog = dialog;
  /* What the engine does itself, for a printer that can't. */
  gtk_print_unix_dialog_set_manual_capabilities(
      print, GTK_PRINT_CAPABILITY_COPIES | GTK_PRINT_CAPABILITY_COLLATE |
                 GTK_PRINT_CAPABILITY_REVERSE | GTK_PRINT_CAPABILITY_SCALE |
                 GTK_PRINT_CAPABILITY_GENERATE_PDF);
  g_autoptr(GKeyFile) file = g_key_file_new();
  const char* text = text_of(fields, "setup");
  if (text && g_key_file_load_from_data(file, text, -1, 0, NULL)) {
    g_autoptr(GtkPrintSettings) settings =
        gtk_print_settings_new_from_key_file(file, NULL, NULL);
    g_autoptr(GtkPageSetup) page =
        gtk_page_setup_new_from_key_file(file, NULL, NULL);
    if (settings) {
      gtk_print_unix_dialog_set_settings(print, settings);
    }
    if (page) {
      gtk_print_unix_dialog_set_page_setup(print, page);
    }
  }
  gtk_window_set_modal(GTK_WINDOW(dialog), TRUE);
  g_signal_connect(dialog, "response", G_CALLBACK(on_print), q);
  gtk_window_present(GTK_WINDOW(dialog));
}

static void ask(const Msg* m, int fd) {
  Question* q = g_new0(Question, 1);
  q->id = m->count;
  g_autoptr(GMappedFile) file = g_mapped_file_new_from_fd(fd, FALSE, NULL);
  if (!file) {
    answer(q, NULL);
    return;
  }
  g_autoptr(GBytes) bytes = g_mapped_file_get_bytes(file);
  g_autoptr(GVariant) fields = g_variant_ref_sink(
      g_variant_new_from_bytes(G_VARIANT_TYPE_VARDICT, bytes, FALSE));
  SvalView* view = find_view(m->view);
  GtkRoot* over = view ? gtk_widget_get_root(GTK_WIDGET(view)) : NULL;
  if (over) {
    q->over = g_object_ref(GTK_WINDOW(over));
    q->gone =
        g_signal_connect(over, "destroy", G_CALLBACK(on_window_gone), q);
  }
  switch (m->code) {
    case DIALOG_FILES:
      ask_files(q, fields);
      return;
    case DIALOG_COLOR:
      ask_color(q, fields);
      break;
    case DIALOG_APP:
      ask_app(q, fields);
      break;
    case DIALOG_PRINT:
      ask_print(q, fields);
      return;
    case DIALOG_ALERT: {
      g_autoptr(GtkAlertDialog) alert = gtk_alert_dialog_new("%s", "");
      const char* title = text_of(fields, "title");
      gtk_alert_dialog_set_message(alert, title ? title : "");
      gtk_alert_dialog_show(alert, q->over);
      answer(q, NULL);
      return;
    }
    default:
      answer(q, NULL);
      return;
  }
  gtk_window_set_modal(GTK_WINDOW(q->dialog), TRUE);
  gtk_window_present(GTK_WINDOW(q->dialog));
}

static void set_accessible(SvalView* self, const char* place) {
  /* ":1.23:/a/path": the bus's name for the engine begins with a colon. */
  const char* path = *place ? strchr(place + 1, ':') : NULL;
  if (!path) {
    return;
  }
  g_autofree char* name = g_strndup(place, path - place);
  g_autoptr(GError) error = NULL;
  GtkAccessible* socket = gtk_at_spi_socket_new(name, path + 1, &error);
  if (!socket) {
    g_printerr("accessibility: %s\n", error->message);
    return;
  }
  g_clear_object(&self->accessible);
  self->accessible = socket;
  gtk_accessible_set_accessible_parent(socket, GTK_ACCESSIBLE(self), NULL);
}

/* A picture for a cursor, at each scale it is shown at. GTK asks for it from
 * 4.16, and takes it once at its own size before. */
typedef GdkTexture* (*CursorPicture)(GdkCursor*, int, double, int*, int*, int*,
                                     int*, gpointer);
static GdkCursor* (*cursor_from_callback)(CursorPicture, gpointer,
                                          GDestroyNotify, GdkCursor*);

typedef struct {
  GdkTexture* texture;
  int width, height, x, y; /* logical pixels */
} Picture;

static void picture_free(gpointer data) {
  g_object_unref(((Picture*)data)->texture);
  g_free(data);
}

static GdkTexture* cursor_picture(GdkCursor* cursor, int size, double scale,
                                  int* width, int* height, int* x, int* y,
                                  gpointer data) {
  const Picture* picture = data;
  *width = picture->width;
  *height = picture->height;
  *x = picture->x;
  *y = picture->y;
  return g_object_ref(picture->texture);
}

static void set_cursor(SvalView* view, const Msg* m, int fd) {
  g_autoptr(GdkCursor) named = gdk_cursor_new_from_name(m->text, NULL);
  g_autoptr(GMappedFile) file =
      fd >= 0 ? g_mapped_file_new_from_fd(fd, FALSE, NULL) : NULL;
  if (!file || m->width <= 0 || m->height <= 0 || m->scale <= 0 ||
      g_mapped_file_get_length(file) < (gsize)m->width * 4 * m->height) {
    gtk_widget_set_cursor(GTK_WIDGET(view), named);
    return;
  }
  g_autoptr(GBytes) bytes = g_mapped_file_get_bytes(file);
  g_autoptr(GdkTexture) texture =
      gdk_memory_texture_new(m->width, m->height, GDK_MEMORY_R8G8B8A8, bytes,
                             (gsize)m->width * 4);
  g_autoptr(GdkCursor) cursor = NULL;
  if (cursor_from_callback) {
    Picture* picture = g_new(Picture, 1);
    *picture = (Picture){.texture = g_object_ref(texture),
                         .width = (int)(m->width / m->scale),
                         .height = (int)(m->height / m->scale),
                         .x = (int)m->x, .y = (int)m->y};
    cursor = cursor_from_callback(cursor_picture, picture, picture_free, named);
  } else if (m->scale == 1) {
    cursor = gdk_cursor_new_from_texture(texture, (int)m->x, (int)m->y, named);
  } else {
    g_autoptr(GdkPixbuf) large = gdk_pixbuf_new_from_bytes(
        bytes, GDK_COLORSPACE_RGB, TRUE, 8, m->width, m->height, m->width * 4);
    g_autoptr(GdkPixbuf) small = gdk_pixbuf_scale_simple(
        large, MAX(1, (int)(m->width / m->scale)),
        MAX(1, (int)(m->height / m->scale)), GDK_INTERP_BILINEAR);
    g_autoptr(GBytes) pixels = gdk_pixbuf_read_pixel_bytes(small);
    g_autoptr(GdkTexture) own = gdk_memory_texture_new(
        gdk_pixbuf_get_width(small), gdk_pixbuf_get_height(small),
        GDK_MEMORY_R8G8B8A8, pixels, gdk_pixbuf_get_rowstride(small));
    cursor = gdk_cursor_new_from_texture(own, (int)m->x, (int)m->y, named);
  }
  gtk_widget_set_cursor(GTK_WIDGET(view), cursor);
}

static void show_window_menu(SvalView* view) {
  if (view->press_event && GTK_IS_WINDOW(view->holder)) {
    gdk_toplevel_show_window_menu(
        GDK_TOPLEVEL(gtk_native_get_surface(GTK_NATIVE(view->holder))),
        view->press_event);
  }
}

/* What keeps the screen on, and the window it is asked through. */
static struct {
  gboolean wanted;
  guint cookie;
  GtkWidget* window;
} awake;

static void on_awake_hidden(GtkWidget* window, gpointer data);

static void let_sleep(void) {
  if (awake.window) {
    g_signal_handlers_disconnect_by_func(awake.window, on_awake_hidden, NULL);
    awake.window = NULL;
  }
  if (awake.cookie) {
    gtk_application_uninhibit(app, awake.cookie);
    awake.cookie = 0;
  }
}

static gboolean stay_awake(gpointer data) {
  GtkWindow* window = gtk_application_get_active_window(app);
  if (awake.wanted && !awake.cookie && window) {
    awake.window = GTK_WIDGET(window);
    g_signal_connect(window, "unmap", G_CALLBACK(on_awake_hidden), NULL);
    awake.cookie = gtk_application_inhibit(
        app, window, GTK_APPLICATION_INHIBIT_IDLE, "Playing");
  }
  return G_SOURCE_REMOVE;
}

/* GTK 4.18 reads freed memory when a window closes that still keeps the
 * screen on (gtk_application_impl_wayland_window_removed). A window is hidden
 * first, so another is asked through once this one is gone. */
static void on_awake_hidden(GtkWidget* window, gpointer data) {
  let_sleep();
  g_idle_add(stay_awake, NULL);
}

static void keep_awake(gboolean on) {
  let_sleep();
  awake.wanted = on;
  stay_awake(NULL);
}

static void send_token(const char* token, uint32_t id) {
  g_autoptr(GBytes) bytes =
      token ? g_bytes_new(token, strlen(token)) : NULL;
  answer_read(GUINT_TO_POINTER(id), bytes);
}

/* What the desktop gives the application in use, for one it opens. */
static void answer_token(int32_t id) {
  if (!ask_for_token(send_token, (uint32_t)id)) {
    g_autoptr(GdkAppLaunchContext) context =
        gdk_display_get_app_launch_context(gdk_display_get_default());
    g_autofree char* token = g_app_launch_context_get_startup_notify_id(
        G_APP_LAUNCH_CONTEXT(context), NULL, NULL);
    send_token(token, (uint32_t)id);
  }
}

static void handle(const Msg* m, int fd) {
  SvalView* view = find_view(m->view);
  switch (m->type) {
    case MSG_FRAME:
      take_frame(m, fd);
      return;
    case MSG_WINDOW:
      make_window(m);
      break;
    case MSG_POPUP:
      show_popup(m);
      break;
    case MSG_CLIPBOARD_ADD:
      clipboard_add(m, fd);
      break;
    case MSG_CLIPBOARD_SET:
      clipboard_set(m->code);
      break;
    case MSG_CLIPBOARD_READ:
      clipboard_read(m);
      break;
    case MSG_DIALOG:
      ask(m, fd);
      break;
    case MSG_KEEP_AWAKE:
      keep_awake(m->down);
      break;
    case MSG_TOKEN:
      answer_token(m->count);
      break;
    default:
      if (!view) {
        if (m->type == MSG_DRAG_START) {
          msg_send(sock, &(Msg){.type = MSG_DRAG_DONE}, -1);
        }
        break;
      }
      switch (m->type) {
        case MSG_HIDE:
          hide(view);
          break;
        case MSG_TITLE:
          gtk_window_set_title(GTK_WINDOW(view->holder), m->text);
          break;
        case MSG_CURSOR:
          set_cursor(view, m, fd);
          break;
        case MSG_MOVE:
          view->press_moves = TRUE;
          break;
        case MSG_MINIMUM:
          gtk_widget_set_size_request(GTK_WIDGET(view), m->width, m->height);
          break;
        case MSG_MAXIMIZE:
          if (m->down) {
            gtk_window_maximize(GTK_WINDOW(view->holder));
          } else {
            gtk_window_unmaximize(GTK_WINDOW(view->holder));
          }
          break;
        case MSG_FULLSCREEN:
          if (m->down) {
            gtk_window_fullscreen(GTK_WINDOW(view->holder));
          } else {
            gtk_window_unfullscreen(GTK_WINDOW(view->holder));
          }
          break;
        case MSG_PRESENT:
          if (m->down) {
            present_behind(view);
          } else {
            present(view, m->text);
          }
          break;
        case MSG_ACCESSIBLE:
          set_accessible(view, m->text);
          break;
        case MSG_CLASS:
          set_class(view, m->text);
          break;
        case MSG_DRAG_START:
          start_drag(view, m, fd);
          break;
        case MSG_DRAG_STATUS:
          set_drop_status(view, m->code);
          break;
        case MSG_DRAG_FINISH:
          finish_drop(m->code);
          break;
        case MSG_BLUR:
          set_blur(view, m, fd);
          break;
        case MSG_OPAQUE:
          take_opaque(view, fd);
          break;
        case MSG_LOCK_POINTER:
          if (m->down) {
            lock_pointer(view, m->count);
          } else {
            unlock_pointer(view);
          }
          break;
        case MSG_WINDOW_MENU:
          show_window_menu(view);
          break;
        case MSG_MINIMIZE:
          gtk_window_minimize(GTK_WINDOW(view->holder));
          break;
        case MSG_INPUT_AREA:
          set_input(view, m);
          break;
        case MSG_INPUT_PLACE:
          gtk_im_context_set_cursor_location(
              view->im, &(GdkRectangle){(int)m->x, (int)m->y, m->width,
                                        MAX(m->height, 1)});
          break;
        case MSG_INPUT_RESET:
          reset_input(view);
          break;
      }
  }
  if (fd >= 0) {
    close(fd);
  }
}

static gboolean on_socket(int fd, GIOCondition condition, gpointer data) {
  Msg m;
  int attached, r;
  handle_set_aside();
  while ((r = msg_recv(sock, &m, &attached, MSG_DONTWAIT)) > 0) {
    handle(&m, attached);
  }
  if (r < 0) {
    g_application_quit(G_APPLICATION(app));
    return G_SOURCE_REMOVE;
  }
  return G_SOURCE_CONTINUE;
}

/* What GTK can show depends on its renderer and the GPU, so the engine
 * allocates from this list. */
static void send_modifiers(GdkDisplay* display) {
  GdkDmabufFormats* formats = gdk_display_get_dmabuf_formats(display);
  for (gsize i = 0; i < gdk_dmabuf_formats_get_n_formats(formats); i++) {
    Msg m = {.type = MSG_MODIFIER};
    gdk_dmabuf_formats_get_format(formats, i, &m.fourcc, &m.modifier);
    if (m.fourcc == FOURCC_ARGB8888) {
      msg_send(sock, &m, -1);
    }
  }
  msg_send(sock, &(Msg){.type = MSG_MODIFIER}, -1);
}

static const char css[] =
    "window.sval, .sval-view { background: none; }"
    /* GTK's plain theme rounds the top alone. This is libadwaita's corner. */
    "window.sval.csd:not(.maximized):not(.fullscreen):not(.tiled)"
    ":not(.tiled-top):not(.tiled-right):not(.tiled-bottom):not(.tiled-left) {"
    "  border-radius: 15px; }" /* CORNER */
    "popover.sval, popover.sval > contents { padding: 0; margin: 0;"
    "  border: none; box-shadow: none; background: none; }";

static void activate(GtkApplication* application, gpointer data) {
  static gboolean started;
  if (started) {
    return;
  }
  started = TRUE;
  GdkDisplay* display = gdk_display_get_default();
  find_protocols(gdk_wayland_display_get_wl_display(display));
  g_autoptr(GtkCssProvider) provider = gtk_css_provider_new();
  gtk_css_provider_load_from_string(provider, css);
  gtk_style_context_add_provider_for_display(
      display, GTK_STYLE_PROVIDER(provider),
      GTK_STYLE_PROVIDER_PRIORITY_APPLICATION);
  /* Until the engine opens its first window, only this holds the program. */
  g_application_hold(G_APPLICATION(application));
  /* The list of layouts ends what the engine waits for, so it goes last. */
  g_autoptr(GdkMonitor) monitor =
      g_list_model_get_item(gdk_display_get_monitors(display), 0);
  if (monitor) {
    send_screen(0, monitor);
  }
  portal = g_dbus_proxy_new_for_bus_sync(
      G_BUS_TYPE_SESSION, G_DBUS_PROXY_FLAGS_DO_NOT_LOAD_PROPERTIES, NULL,
      "org.freedesktop.portal.Desktop", "/org/freedesktop/portal/desktop",
      "org.freedesktop.portal.Settings", NULL, NULL);
  if (portal) {
    g_signal_connect(portal, "g-signal", G_CALLBACK(on_portal), NULL);
    /* At login it may come after Sval. */
    g_signal_connect(portal, "notify::g-name-owner", G_CALLBACK(send_look),
                     NULL);
  }
  send_look();
  g_signal_connect(gtk_settings_get_default(), "notify", G_CALLBACK(send_look),
                   NULL);
  for (guint code = CLIPBOARD_COPY; code <= CLIPBOARD_SELECTION; code++) {
    g_signal_connect(clipboard(code), "changed",
                     G_CALLBACK(on_clipboard_changed), GUINT_TO_POINTER(code));
    on_clipboard_changed(clipboard(code), GUINT_TO_POINTER(code));
  }
  send_modifiers(display);
  g_unix_fd_add(sock, G_IO_IN | G_IO_HUP, on_socket, NULL);
}

/* GTK takes the desktop's leave to raise a window out of the environment as
 * it loads, and the engine passes that on to the Sval already running. The
 * kernel keeps the environment as the program was given it. */
static void restore_token(void) {
  g_autofree char* given = NULL;
  gsize size = 0;
  if (!g_file_get_contents("/proc/self/environ", &given, &size, NULL)) {
    return;
  }
  for (const char* entry = given; entry < given + size;
       entry += strlen(entry) + 1) {
    const char* value = strchr(entry, '=');
    if (g_str_has_prefix(entry, "XDG_ACTIVATION_TOKEN=")) {
      setenv("XDG_ACTIVATION_TOKEN", value + 1, 1);
    } else if (g_str_has_prefix(entry, "DESKTOP_STARTUP_ID=")) {
      setenv("DESKTOP_STARTUP_ID", value + 1, 1);
    }
  }
}

/* Names the build the library belongs to, as Sval's other programs do. */
__attribute__((used)) static const char build_id[] = SVAL_BUILD_ID;

__attribute__((visibility("default"))) int sval_window_run(int argc,
                                                           char** argv) {
  int pair[2];
  if (socketpair(AF_UNIX, SOCK_SEQPACKET, 0, pair) != 0) {
    perror("socketpair");
    return 1;
  }
  const pid_t pid = fork();
  if (pid < 0) {
    perror("fork");
    return 1;
  }
  if (pid == 0) {
    char number[16];
    snprintf(number, sizeof number, "%d", pair[1]);
    setenv(SVAL_WINDOW_FD_ENV, number, 1);
    /* The engine opens no window of its own. */
    setenv("MOZ_HEADLESS", "1", 1);
    restore_token();
    close(pair[0]);
    execvp(argv[1], argv + 1);
    perror(argv[1]);
    _exit(127);
  }
  close(pair[1]);
  sock = pair[0];
  show_stats = g_getenv("SVAL_WINDOW_STATS") != NULL;
  /* On Intel graphics GTK's Vulkan renderer takes several milliseconds longer
   * than its OpenGL one to draw a window at a new size. Before 4.18 the name
   * opengl was an older renderer's. */
  const gboolean renamed = gtk_check_version(4, 18, 0) == NULL;
  g_setenv("GSK_RENDERER", renamed ? "opengl" : "ngl", FALSE);
  cursor_from_callback = dlsym(RTLD_DEFAULT, "gdk_cursor_new_from_callback");
  push_copy = dlsym(RTLD_DEFAULT, "gtk_snapshot_push_copy");
  append_paste = dlsym(RTLD_DEFAULT, "gtk_snapshot_append_paste");
  views = g_hash_table_new(NULL, NULL);
  app = gtk_application_new("app.sval.window", G_APPLICATION_NON_UNIQUE);
  g_signal_connect(app, "activate", G_CALLBACK(activate), NULL);
  const int result = g_application_run(G_APPLICATION(app), 1, argv);
  /* The engine lets go of the socket as it ends, or as it restarts, which
   * keeps its process id for the next Sval. Only an end has a status. */
  for (int i = 0; i < 50; i++) {
    int status;
    if (waitpid(pid, &status, WNOHANG) == pid) {
      return WIFEXITED(status) ? WEXITSTATUS(status) : 1;
    }
    g_usleep(20 * 1000);
  }
  return result;
}
