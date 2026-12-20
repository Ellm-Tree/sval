/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalSoftwarePicture.h"

#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#include "SvalWindowHost.h"
#include "mozilla/gfx/Logging.h"

namespace mozilla::widget {

SvalSoftwarePicture::File::~File() {
  if (mData) {
    munmap(mData, mLength);
  }
  if (mFd >= 0) {
    close(mFd);
  }
}

SvalSoftwarePicture::~SvalSoftwarePicture() = default;

RefPtr<gfx::DrawTarget> SvalSoftwarePicture::Start(
    const LayoutDeviceIntSize& aSize) {
  const gfx::IntSize size = aSize.ToUnknownSize();
  if (size.IsEmpty()) {
    return nullptr;
  }
  if (!mDrawing || mDrawing->GetSize() != size) {
    mDrawing = gfx::Factory::CreateDrawTarget(gfx::BackendType::SKIA, size,
                                              gfx::SurfaceFormat::B8G8R8A8);
  }
  return mDrawing;
}

SvalSoftwarePicture::File* SvalSoftwarePicture::TakeFile(size_t aLength) {
  for (size_t i = mFiles.Length(); i-- > 0;) {
    if (SvalWindowHost::WindowHasBuffer(mFiles[i]->mId)) {
      continue;
    }
    if (mFiles[i]->mLength == aLength) {
      return mFiles[i].get();
    }
    mFiles.RemoveElementAt(i);
  }
  auto file = MakeUnique<File>();
  file->mFd = SvalWindowHost::MakeFile(""_ns);
  if (file->mFd < 0 || ftruncate(file->mFd, off_t(aLength)) != 0) {
    return nullptr;
  }
  void* data = mmap(nullptr, aLength, PROT_READ | PROT_WRITE, MAP_SHARED,
                    file->mFd, 0);
  if (data == MAP_FAILED) {
    return nullptr;
  }
  file->mData = data;
  file->mLength = aLength;
  file->mId = SvalWindowHost::NewBufferId();
  mFiles.AppendElement(std::move(file));
  return mFiles.LastElement().get();
}

void SvalSoftwarePicture::Send() {
  uint8_t* from = nullptr;
  gfx::IntSize size;
  int32_t stride = 0;
  gfx::SurfaceFormat format;
  if (!mDrawing || !mDrawing->LockBits(&from, &size, &stride, &format)) {
    return;
  }
  const size_t length = size_t(stride) * size_t(size.height);
  File* file = TakeFile(length);
  if (file) {
    memcpy(file->mData, from, length);
  }
  mDrawing->ReleaseBits(from);
  if (!file) {
    gfxCriticalNoteOnce << "No memory for a picture of " << size;
    return;
  }
  if (size != mSentSize) {
    SvalWindowHost::EndResize();
    mSentSize = size;
  }
  Msg msg = {.type = MSG_FRAME, .view = mView, .buffer = file->mId};
  msg.width = msg.buffer_width = size.width;
  msg.height = msg.buffer_height = size.height;
  msg.stride = uint32_t(stride);
  SvalWindowHost::GiveBuffer(file->mId);
  SvalWindowHost::Send(msg, file->mFd);
}

}  // namespace mozilla::widget
