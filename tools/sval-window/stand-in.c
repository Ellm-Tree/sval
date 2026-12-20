/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/* A stand-in for the engine, to try the window without one. It draws a page
 * with a red line on its right edge and a green one on its bottom edge, which
 * show any frame where the page and the window differ in size. STAND_IN_MS is
 * how long each picture takes it. */

#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES3/gl3.h>
#include <GLES2/gl2ext.h>
#include <fcntl.h>
#include <gbm.h>
#include <stdio.h>
#include <stdlib.h>

#include "SvalWindowProtocol.h"

#define BUFFERS 4
#define VIEWS 3

typedef struct {
  struct gbm_bo* bo;
  GLuint texture, fbo;
  int width, height, busy;
} Buffer;

typedef struct {
  Buffer buffers[BUFFERS];
  int width, height, dirty;
  double scale, x, y;
  float hits;
} View;

static View views[VIEWS];
static int sock, draw_ms = 8;
static uint64_t modifiers[64];
static unsigned n_modifiers;
static struct gbm_device* gbm;
static EGLDisplay display;
static GLuint program;
static PFNEGLCREATEIMAGEKHRPROC create_image;
static PFNEGLDESTROYIMAGEKHRPROC destroy_image;
static PFNGLEGLIMAGETARGETTEXTURE2DOESPROC image_target;

static const char vertex_src[] =
    "#version 300 es\n"
    "void main() {"
    "  vec2 c = vec2(float((gl_VertexID & 1) << 2),"
    "                float((gl_VertexID & 2) << 1));"
    "  gl_Position = vec4(c - 1.0, 0.0, 1.0); }";

/* The buffer's first row is the picture's top, so y runs down the page. */
static const char fragment_src[] =
    "#version 300 es\n"
    "precision highp float; out vec4 o;"
    "uniform vec2 size, pointer; uniform float scale, hits; uniform int popup;"
    "float box(vec2 p, vec2 a, vec2 b, float r) {"
    "  vec2 q = abs(p - (a + b) * 0.5) - (b - a) * 0.5 + r;"
    "  float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;"
    "  return clamp(0.5 - d * scale, 0.0, 1.0); }"
    "vec4 over(vec4 a, vec3 c, float k) {"
    "  return vec4(c * k, k) + a * (1.0 - k); }"
    "void main() {"
    "  vec2 p = gl_FragCoord.xy / scale, s = size / scale; o = vec4(0.0);"
    "  if (popup == 1) {"
    "    float row = floor((p.y - 8.0) / 34.0), y = 8.0 + row * 34.0;"
    "    if (p.y < 8.0 || p.y > s.y - 8.0) return;"
    "    if (pointer.x > 0.0 && pointer.y >= y && pointer.y < y + 34.0)"
    "      o = over(o, vec3(0.2, 0.42, 1.0),"
    "               box(p, vec2(6.0, y + 1.0), vec2(s.x - 6.0, y + 33.0), 8.0));"
    "    o = over(o, vec3(0.92), box(p, vec2(20.0, y + 12.0),"
    "             vec2(90.0 + 90.0 * fract(row * 0.37), y + 21.0), 4.0));"
    "    return; }"
    "  for (int i = 0; i < 4; i++) {"
    "    float x = 12.0 + float(i) * 170.0;"
    "    o = over(o, vec3(0.62, 0.67, 0.95), (i == 0 ? 0.55 : 0.22) *"
    "             box(p, vec2(x, 8.0), vec2(x + 160.0, 36.0), 9.0)); }"
    "  float page = box(p, vec2(8.0, 44.0), s - 8.0, 10.0);"
    "  o = over(o, mix(vec3(0.97), vec3(0.98, 0.86, 0.62), mod(hits, 2.0)),"
    "           page);"
    "  for (int i = 0; i < 60; i++) {"
    "    float y = 76.0 + float(i) * 26.0;"
    "    float w = (s.x - 80.0) * (0.55 + 0.4 * fract(float(i) * 0.618));"
    "    o = over(o, vec3(0.3, 0.33, 0.42),"
    "             page * box(p, vec2(40.0, y), vec2(40.0 + w, y + 11.0), 4.0)); }"
    "  o = over(o, vec3(0.2, 0.42, 1.0),"
    "           box(p, pointer - 7.0, pointer + 7.0, 7.0));"
    "  if (p.x > s.x - 3.0) o = vec4(1.0, 0.1, 0.3, 1.0);"
    "  if (p.y > s.y - 3.0) o = vec4(0.1, 0.9, 0.4, 1.0); }";

static GLuint shader(GLenum type, const char* src) {
  GLuint s = glCreateShader(type);
  glShaderSource(s, 1, &src, NULL);
  glCompileShader(s);
  GLint ok;
  glGetShaderiv(s, GL_COMPILE_STATUS, &ok);
  if (!ok) {
    char log[1024];
    glGetShaderInfoLog(s, sizeof log, NULL, log);
    fprintf(stderr, "stand-in shader: %s\n", log);
    exit(1);
  }
  return s;
}

static int start(void) {
  const char* node = getenv("STAND_IN_GPU");
  const int fd = open(node ? node : "/dev/dri/renderD128", O_RDWR | O_CLOEXEC);
  if (fd < 0 || !(gbm = gbm_create_device(fd))) {
    perror("stand-in: render node");
    return 0;
  }
  display = eglGetPlatformDisplay(EGL_PLATFORM_GBM_KHR, gbm, NULL);
  eglInitialize(display, NULL, NULL);
  eglBindAPI(EGL_OPENGL_ES_API);
  const EGLint attrs[] = {EGL_CONTEXT_CLIENT_VERSION, 3, EGL_NONE};
  const EGLContext context =
      eglCreateContext(display, EGL_NO_CONFIG_KHR, EGL_NO_CONTEXT, attrs);
  if (!eglMakeCurrent(display, EGL_NO_SURFACE, EGL_NO_SURFACE, context)) {
    fprintf(stderr, "stand-in: no GL context (%x)\n", eglGetError());
    return 0;
  }
  create_image = (PFNEGLCREATEIMAGEKHRPROC)eglGetProcAddress("eglCreateImageKHR");
  destroy_image =
      (PFNEGLDESTROYIMAGEKHRPROC)eglGetProcAddress("eglDestroyImageKHR");
  image_target = (PFNGLEGLIMAGETARGETTEXTURE2DOESPROC)eglGetProcAddress(
      "glEGLImageTargetTexture2DOES");
  program = glCreateProgram();
  glAttachShader(program, shader(GL_VERTEX_SHADER, vertex_src));
  glAttachShader(program, shader(GL_FRAGMENT_SHADER, fragment_src));
  glLinkProgram(program);
  GLuint vao;
  glGenVertexArrays(1, &vao);
  glBindVertexArray(vao);
  return 1;
}

static int make_buffer(Buffer* b, int width, int height) {
  if (b->bo) {
    glDeleteFramebuffers(1, &b->fbo);
    glDeleteTextures(1, &b->texture);
    gbm_bo_destroy(b->bo);
  }
  b->bo = gbm_bo_create_with_modifiers2(gbm, width, height, FOURCC_ARGB8888,
                                        modifiers, n_modifiers,
                                        GBM_BO_USE_RENDERING);
  if (!b->bo) {
    return 0;
  }
  b->width = width;
  b->height = height;
  const EGLImageKHR image =
      create_image(display, EGL_NO_CONTEXT, EGL_NATIVE_PIXMAP_KHR,
                   (EGLClientBuffer)b->bo, NULL);
  glGenTextures(1, &b->texture);
  glBindTexture(GL_TEXTURE_2D, b->texture);
  image_target(GL_TEXTURE_2D, (GLeglImageOES)image);
  glGenFramebuffers(1, &b->fbo);
  glBindFramebuffer(GL_FRAMEBUFFER, b->fbo);
  glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D,
                         b->texture, 0);
  destroy_image(display, image);
  return glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE;
}

static void draw(uint32_t id) {
  View* v = &views[id];
  int index = 0;
  while (index < BUFFERS && v->buffers[index].busy) {
    index++;
  }
  if (index == BUFFERS || !v->width) {
    return; /* Drawn once a buffer comes back. */
  }
  Buffer* b = &v->buffers[index];
  if ((b->width != v->width || b->height != v->height) &&
      !make_buffer(b, v->width, v->height)) {
    fprintf(stderr, "stand-in: no %d x %d buffer\n", v->width, v->height);
    exit(1);
  }
  usleep(draw_ms * 1000);
  glBindFramebuffer(GL_FRAMEBUFFER, b->fbo);
  glViewport(0, 0, b->width, b->height);
  glUseProgram(program);
  glUniform2f(glGetUniformLocation(program, "size"), b->width, b->height);
  glUniform2f(glGetUniformLocation(program, "pointer"), v->x, v->y);
  glUniform1f(glGetUniformLocation(program, "scale"), v->scale);
  glUniform1f(glGetUniformLocation(program, "hits"), v->hits);
  glUniform1i(glGetUniformLocation(program, "popup"), id == 2);
  glDrawArrays(GL_TRIANGLES, 0, 3);
  glFinish();

  const int fd = gbm_bo_get_fd(b->bo);
  const Msg m = {.type = MSG_FRAME, .view = id, .width = b->width,
                 .height = b->height, .buffer_width = b->width,
                 .buffer_height = b->height, .buffer = index,
                 .fourcc = FOURCC_ARGB8888,
                 .stride = gbm_bo_get_stride(b->bo),
                 .offset = gbm_bo_get_offset(b->bo, 0),
                 .modifier = gbm_bo_get_modifier(b->bo), .scale = v->scale};
  b->busy = 1;
  v->dirty = 0;
  msg_send(sock, &m, fd);
  close(fd);
}

static void handle(const Msg* m) {
  if (m->type == MSG_MODIFIER && !m->fourcc) {
    const Msg w = {.type = MSG_WINDOW, .view = 1, .width = 1100, .height = 700};
    msg_send(sock, &w, -1);
    return;
  }
  if (m->type == MSG_MODIFIER) {
    /* A layout with planes of metadata would need a descriptor for each. */
    if (n_modifiers < 64 && gbm_device_get_format_modifier_plane_count(
                                gbm, FOURCC_ARGB8888, m->modifier) == 1) {
      modifiers[n_modifiers++] = m->modifier;
    }
    return;
  }
  if (m->view >= VIEWS) {
    return;
  }
  View* v = &views[m->view];
  switch (m->type) {
    case MSG_SIZE:
      v->width = m->width;
      v->height = m->height;
      v->scale = m->scale;
      v->dirty = 1;
      break;
    case MSG_RELEASE:
      v->buffers[m->buffer].busy = 0;
      break;
    case MSG_MOTION:
      v->x = m->x;
      v->y = m->y;
      v->dirty = 1;
      break;
    case MSG_LEAVE:
      v->x = v->y = -100;
      v->dirty = 1;
      break;
    case MSG_BUTTON:
      fprintf(stderr, "button %u %s at %.1f, %.1f in view %u\n", m->code,
              m->down ? "down" : "up", m->x, m->y, m->view);
      if (m->view == 1 && m->down && m->code == 3) {
        const Msg p = {.type = MSG_POPUP, .view = 2, .parent = 1,
                       .width = 220, .height = 8 * 34 + 16,
                       .x = m->x, .y = m->y};
        msg_send(sock, &p, -1);
        View* popup = &views[2];
        popup->scale = v->scale;
        popup->width = (int)(p.width * v->scale + 0.5);
        popup->height = (int)(p.height * v->scale + 0.5);
        popup->dirty = 1;
      } else if (m->view == 2 && !m->down) {
        const Msg p = {.type = MSG_HIDE, .view = 2};
        msg_send(sock, &p, -1);
      } else if (m->down && m->y < 44) {
        const Msg p = {.type = MSG_MOVE, .view = 1};
        msg_send(sock, &p, -1);
      } else if (m->down) {
        v->hits++;
        v->dirty = 1;
      }
      break;
    case MSG_TEXT:
      fprintf(stderr, "text \"%s\"\n", m->text);
      v->hits++;
      v->dirty = 1;
      break;
    case MSG_KEY:
      if (m->down) {
        fprintf(stderr, "key %x, modifiers %x, types \"%s\"\n", m->code,
                m->state, m->text);
      }
      break;
    case MSG_CLOSE:
      exit(0);
  }
}

int main(void) {
  const char* number = getenv(SVAL_WINDOW_FD_ENV);
  if (!number) {
    fprintf(stderr, "stand-in: run it through sval-window\n");
    return 2;
  }
  sock = atoi(number);
  if (getenv("STAND_IN_MS")) {
    draw_ms = atoi(getenv("STAND_IN_MS"));
  }
  if (!start()) {
    return 1;
  }
  for (;;) {
    /* Everything waiting is read before anything is drawn, so a new size
     * replaces one not yet started. */
    Msg m;
    int fd, r, flags = 0;
    while ((r = msg_recv(sock, &m, &fd, flags)) > 0) {
      flags = MSG_DONTWAIT;
      handle(&m);
    }
    if (r < 0) {
      return 0;
    }
    for (uint32_t id = 1; id < VIEWS; id++) {
      if (views[id].dirty) {
        draw(id);
      }
    }
  }
}
