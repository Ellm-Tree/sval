/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalSoftwarePicture_h_
#define SvalSoftwarePicture_h_

#include "Units.h"
#include "mozilla/RefPtr.h"
#include "mozilla/UniquePtr.h"
#include "mozilla/gfx/2D.h"
#include "nsTArray.h"

namespace mozilla::widget {

// What WebRender draws of a hosted widget without the GPU, and the files in
// memory that take each picture to sval-window. The drawing is kept between
// pictures, for WebRender redraws only what changed. Render thread only.
class SvalSoftwarePicture final {
 public:
  explicit SvalSoftwarePicture(uint32_t aView) : mView(aView) {}
  ~SvalSoftwarePicture();

  RefPtr<gfx::DrawTarget> Start(const LayoutDeviceIntSize& aSize);
  void Send();

 private:
  struct File {
    ~File();
    uint32_t mId = 0;
    int mFd = -1;
    void* mData = nullptr;
    size_t mLength = 0;
  };
  File* TakeFile(size_t aLength);

  const uint32_t mView;
  RefPtr<gfx::DrawTarget> mDrawing;
  gfx::IntSize mSentSize;
  nsTArray<UniquePtr<File>> mFiles;
};

}  // namespace mozilla::widget

#endif
