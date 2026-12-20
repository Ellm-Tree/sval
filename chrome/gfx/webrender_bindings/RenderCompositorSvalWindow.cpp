/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "RenderCompositorSvalWindow.h"

#include <fcntl.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include "GLContext.h"
#include "GLContextEGL.h"
#include "GLLibraryEGL.h"
#include "MozFramebuffer.h"
#include "mozilla/gfx/Logging.h"
#include "mozilla/gfx/gfxVars.h"
#include "mozilla/webrender/RenderThread.h"
#include "mozilla/widget/CompositorWidget.h"
#include "mozilla/widget/DMABufFormats.h"
#include "mozilla/widget/DMABufSurface.h"
#include "mozilla/widget/SvalWindowHost.h"

namespace mozilla::wr {

using widget::SvalWindowHost;

UniquePtr<RenderCompositor> RenderCompositorSvalWindow::Create(
    const RefPtr<widget::CompositorWidget>& aWidget, nsACString& aError) {
  if (!SvalWindowHost::IsHosted()) {
    return nullptr;
  }
  RefPtr<gl::GLContext> gl = RenderThread::Get()->SingletonGL(aError);
  if (!gl) {
    gfxCriticalNote << "No GL for Sval's window: " << aError.BeginReading();
    return nullptr;
  }
  // Without one, or where the driver is known to crash on them, the caller
  // draws without the GPU.
  if (!gfx::gfxVars::UseDMABuf() || !SvalWindowHost::BufferFormat()) {
    aError.AssignLiteral("sval-window shows no graphics buffers");
    return nullptr;
  }
  return MakeUnique<RenderCompositorSvalWindow>(aWidget, std::move(gl));
}

RenderCompositorSvalWindow::RenderCompositorSvalWindow(
    const RefPtr<widget::CompositorWidget>& aWidget,
    RefPtr<gl::GLContext>&& aGL)
    : RenderCompositor(aWidget), mGL(std::move(aGL)) {}

RenderCompositorSvalWindow::~RenderCompositorSvalWindow() {
  if (mGL->MakeCurrent()) {
    mBuffers.Clear();
  }
}

bool RenderCompositorSvalWindow::MakeCurrent() { return mGL->MakeCurrent(); }

LayoutDeviceIntSize RenderCompositorSvalWindow::GetBufferSize() {
  return mDocumentSize.IsEmpty() ? mWidget->GetClientSize() : mDocumentSize;
}

// A buffer is larger than its picture, in steps, so that a window being
// resized draws into the buffers it has: the driver clears and maps each new
// one, which takes the GPU longer than the picture.
static const int32_t kBufferStep = 256;

static gfx::IntSize BufferSizeFor(const LayoutDeviceIntSize& aSize) {
  const auto up = [](int32_t aLength) {
    return (aLength + kBufferStep - 1) / kBufferStep * kBufferStep;
  };
  return {up(aSize.width), up(aSize.height)};
}

static bool Fits(const gfx::IntSize& aBuffer, const gfx::IntSize& aNeeded) {
  // One step over, so a size on the edge of a step keeps its buffers.
  return aBuffer.width >= aNeeded.width && aBuffer.height >= aNeeded.height &&
         aBuffer.width <= aNeeded.width + kBufferStep &&
         aBuffer.height <= aNeeded.height + kBufferStep;
}

RenderCompositorSvalWindow::Buffer* RenderCompositorSvalWindow::TakeBuffer(
    const LayoutDeviceIntSize& aSize) {
  const gfx::IntSize needed = BufferSizeFor(aSize);
  Buffer* free = nullptr;
  for (size_t i = mBuffers.Length(); i-- > 0;) {
    Buffer* buffer = mBuffers[i].get();
    if (SvalWindowHost::WindowHasBuffer(buffer->mId)) {
      continue;
    }
    if (Fits(buffer->mFramebuffer->mSize, needed)) {
      free = buffer;
    } else {
      mBuffers.RemoveElementAt(i);
    }
  }
  if (free) {
    free->mPicture = aSize.ToUnknownSize();
    return free;
  }

  RefPtr<widget::DRMFormat> format = SvalWindowHost::BufferFormat();
  if (!format) {
    return nullptr;
  }
  auto buffer = MakeUnique<Buffer>();
  buffer->mId = SvalWindowHost::NewBufferId();
  buffer->mPicture = aSize.ToUnknownSize();
  buffer->mSurface = DMABufSurfaceRGBA::CreateDMABufSurface(
      mGL, needed.width, needed.height, DMABUF_TEXTURE | DMABUF_USE_MODIFIERS,
      format);
  if (!buffer->mSurface || !buffer->mSurface->CreateTexture(mGL)) {
    gfxCriticalNote << "No graphics buffer for Sval's window, " << aSize;
    return nullptr;
  }
  // Depth is of use within a frame alone, so buffers of a size share it.
  const GLuint texture = buffer->mSurface->GetTexture();
  for (const auto& other : mBuffers) {
    if (other->mFramebuffer->mSize == needed) {
      buffer->mFramebuffer =
          gl::MozFramebuffer::CreateForBackingWithSharedDepthAndStencil(
              needed, /* samples */ 0, LOCAL_GL_TEXTURE_2D, texture,
              other->mFramebuffer->GetDepthAndStencilBuffer());
      break;
    }
  }
  if (!buffer->mFramebuffer) {
    buffer->mFramebuffer = gl::MozFramebuffer::CreateForBacking(
        mGL, needed, /* samples */ 0, /* depthStencil */ true,
        LOCAL_GL_TEXTURE_2D, texture);
  }
  if (!buffer->mFramebuffer) {
    gfxCriticalNote << "No framebuffer for Sval's window, " << aSize;
    return nullptr;
  }
  mBuffers.AppendElement(std::move(buffer));
  return mBuffers.LastElement().get();
}

uint32_t RenderCompositorSvalWindow::GetMaxPartialPresentRects() {
  return gfx::gfxVars::WebRenderMaxPartialPresentRects();
}

size_t RenderCompositorSvalWindow::GetBufferAge() const {
  return mDrawing && mDrawing->mFrame ? mFrame + 1 - mDrawing->mFrame : 0;
}

void RenderCompositorSvalWindow::ForgetPictures() {
  for (const auto& buffer : mBuffers) {
    buffer->mFrame = 0;
  }
}

bool RenderCompositorSvalWindow::BeginFrame() {
  if (!MakeCurrent()) {
    return false;
  }
  if (GetBufferSize().IsEmpty()) {
    return false;
  }
  mDrawing = TakeBuffer(GetBufferSize());
  if (!mDrawing) {
    RenderThread::Get()->HandleWebRenderError(WebRenderError::NEW_SURFACE);
    return false;
  }
  // WebRender's record of what changed is of pictures of one size.
  if (mDrawing->mPicture != mGivenSize) {
    ForgetPictures();
  }
  mGL->fBindFramebuffer(LOCAL_GL_FRAMEBUFFER, mDrawing->mFramebuffer->mFB);
  return true;
}

void RenderCompositorSvalWindow::CancelFrame() {
  ForgetPictures();
  mDrawing = nullptr;
  mGL->fBindFramebuffer(LOCAL_GL_FRAMEBUFFER, 0);
}

// linux/dma-buf.h, which the headers Sval builds against may predate.
struct ImportSyncFile {
  uint32_t mFlags;
  int32_t mFd;
};
static constexpr uint32_t kSyncWrite = 2;  // DMA_BUF_SYNC_WRITE

// Leaves in the buffer the fence of the drawing done to it, which GTK waits
// for on the GPU. False when the driver or the kernel has no such fence.
static bool AttachFence(gl::GLContext* aGL, int aBuffer) {
  const auto& egl = gl::GLContextEGL::Cast(aGL)->mEgl;
  if (!egl->IsExtensionSupported(gl::EGLExtension::ANDROID_native_fence_sync)) {
    return false;
  }
  EGLSync sync =
      egl->fCreateSync(LOCAL_EGL_SYNC_NATIVE_FENCE_ANDROID, nullptr);
  if (!sync) {
    return false;
  }
  // The fence has a descriptor once its commands are flushed.
  aGL->fFlush();
  const int fence = egl->fDupNativeFenceFDANDROID(sync);
  egl->fDestroySync(sync);
  if (fence < 0) {
    return false;
  }
  ImportSyncFile import = {kSyncWrite, fence};
  const bool attached =
      ioctl(aBuffer, _IOW('b', 3, ImportSyncFile), &import) == 0;
  close(fence);
  return attached;
}

RenderedFrameId RenderCompositorSvalWindow::EndFrame(
    const nsTArray<DeviceIntRect>& aDirtyRects) {
  const RenderedFrameId frameId = GetNextRenderFrameId();
  Buffer* buffer = mDrawing;
  mDrawing = nullptr;
  mGL->fBindFramebuffer(LOCAL_GL_FRAMEBUFFER, 0);
  if (!buffer) {
    return frameId;
  }

  const bool resized = buffer->mPicture != mGivenSize;
  if (resized) {
    SvalWindowHost::EndResize();
  }
  mGivenSize = buffer->mPicture;
  buffer->mFrame = ++mFrame;
  Msg msg = {.type = MSG_FRAME,
             .view = mWidget->SvalView(),
             .buffer = buffer->mId};
  msg.width = buffer->mPicture.width;
  msg.height = buffer->mPicture.height;
  msg.buffer_width = buffer->mFramebuffer->mSize.width;
  msg.buffer_height = buffer->mFramebuffer->mSize.height;
  if (!resized && UsePartialPresent()) {
    gfx::IntRect changed;
    for (const DeviceIntRect& rect : aDirtyRects) {
      changed = changed.Union(
          gfx::IntRect(rect.min.x, rect.min.y, rect.width(), rect.height()));
    }
    changed = changed.Intersect(gfx::IntRect({}, buffer->mPicture));
    msg.down = 1;
    msg.x = changed.x;
    msg.y = changed.y;
    msg.dx = changed.width;
    msg.dy = changed.height;
  }
  int fd = -1;
  if (buffer->mSurface->GetPlane(&fd, &msg.fourcc, &msg.modifier, &msg.stride,
                                 &msg.offset)) {
    // NVIDIA's driver reads a buffer without regard for the fence on it.
    if (mGL->Vendor() == gl::GLVendor::NVIDIA || !AttachFence(mGL, fd)) {
      mGL->fFinish();
    }
    SvalWindowHost::GiveBuffer(buffer->mId);
    SvalWindowHost::Send(msg, fd);
  } else {
    gfxCriticalNoteOnce << "A picture for sval-window has several planes";
    RenderThread::Get()->HandleWebRenderError(WebRenderError::NEW_SURFACE);
  }
  return frameId;
}

}  // namespace mozilla::wr
