/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef RenderCompositorSvalWindow_h_
#define RenderCompositorSvalWindow_h_

#include "GLTypes.h"
#include "mozilla/UniquePtr.h"
#include "mozilla/webrender/RenderCompositor.h"

class DMABufSurfaceRGBA;

namespace mozilla::gl {
class MozFramebuffer;
}

namespace mozilla::wr {

// Draws a widget into graphics buffers and hands each finished one to
// sval-window. WebRender draws to the framebuffer bound when its frame
// begins (Device::begin_frame), which here is the buffer's.
class RenderCompositorSvalWindow final : public RenderCompositor {
 public:
  static UniquePtr<RenderCompositor> Create(
      const RefPtr<widget::CompositorWidget>& aWidget, nsACString& aError);

  RenderCompositorSvalWindow(const RefPtr<widget::CompositorWidget>& aWidget,
                             RefPtr<gl::GLContext>&& aGL);
  virtual ~RenderCompositorSvalWindow();

  bool BeginFrame() override;
  void CancelFrame() override;
  RenderedFrameId EndFrame(const nsTArray<DeviceIntRect>& aDirtyRects) override;
  void Pause() override {}
  bool Resume() override { return true; }
  bool MakeCurrent() override;

  gl::GLContext* gl() const override { return mGL; }

  // A page is drawn at the size it was laid out for, which the window waits
  // for. The widget can be at another by then.
  bool UsesDocumentSize() override { return true; }
  void SetDocumentSize(const LayoutDeviceIntSize& aSize) override {
    mDocumentSize = aSize;
  }
  LayoutDeviceIntSize GetBufferSize() override;

  // Each buffer keeps its picture, so WebRender draws over what changed since
  // the buffer was drawn to last.
  bool UsePartialPresent() override { return GetMaxPartialPresentRects() > 0; }
  uint32_t GetMaxPartialPresentRects() override;
  bool ShouldDrawPreviousPartialPresentRegions() override { return true; }
  size_t GetBufferAge() const override;

  // A buffer's first row is the picture's top.
  bool SurfaceOriginIsTopLeft() override { return true; }

 private:
  struct Buffer {
    uint32_t mId;
    RefPtr<DMABufSurfaceRGBA> mSurface;
    UniquePtr<gl::MozFramebuffer> mFramebuffer;
    // What the window shows of it, from its top left.
    gfx::IntSize mPicture;
    // The frame it holds, or 0 when that can't be built on.
    uint64_t mFrame = 0;
  };
  Buffer* TakeBuffer(const LayoutDeviceIntSize& aSize);
  void ForgetPictures();

  RefPtr<gl::GLContext> mGL;
  LayoutDeviceIntSize mDocumentSize;
  nsTArray<UniquePtr<Buffer>> mBuffers;
  Buffer* mDrawing = nullptr;
  gfx::IntSize mGivenSize;
  // Counts the frames drawn.
  uint64_t mFrame = 0;
};

}  // namespace mozilla::wr

#endif
