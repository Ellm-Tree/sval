/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalCheckedFiles.h"

#include <array>

#include "mozilla/Atomics.h"
#include "mozilla/ScopeExit.h"
#include "mozilla/dom/File.h"
#include "mozilla/dom/Promise.h"
#include "mozilla/dom/StreamBlobImpl.h"
#include "nsFileStreams.h"
#include "nsIFile.h"
#include "nsPrintfCString.h"
#include "nsProxyRelease.h"
#include "nsString.h"
#include "nsThreadUtils.h"
#include "private/pprio.h"
#include "prio.h"
#include "xpcpublic.h"

#if defined(XP_WIN)
#  include <windows.h>
#  include "nsWindowsHelpers.h"
#else
#  include <errno.h>
#  include <fcntl.h>
#  include <sys/stat.h>
#  include <unistd.h>
#  if defined(XP_LINUX)
#    include <limits.h>
#    include <sys/syscall.h>
#  endif
#endif

namespace mozilla::sval {

// What opening a path answers when the path goes through a link, or reaches
// something that is not a regular file, or not the file that was checked.
static constexpr nsresult kNotThatFile = NS_ERROR_FILE_UNRECOGNIZED_PATH;

// A file id can be given to a new file once its own file is deleted, so the
// creation time is part of what a file is. It is zero where the file system
// keeps none.
struct FileIdentity {
  uint64_t mVolume = 0;
  std::array<uint8_t, 16> mId{};
  int64_t mCreated = 0;

  bool operator==(const FileIdentity& aOther) const {
    return mVolume == aOther.mVolume && mId == aOther.mId &&
           mCreated == aOther.mCreated;
  }
};

struct OpenedFile {
  PRFileDesc* mFD = nullptr;
  FileIdentity mIdentity;
  int64_t mSize = 0;
  // In microseconds, as BaseBlobImpl keeps it.
  int64_t mLastModified = 0;
};

#if defined(XP_WIN)

static nsresult ErrorFor(DWORD aError) {
  switch (aError) {
    case ERROR_FILE_NOT_FOUND:
    case ERROR_PATH_NOT_FOUND:
      return NS_ERROR_FILE_NOT_FOUND;
    case ERROR_ACCESS_DENIED:
    case ERROR_SHARING_VIOLATION:
    case ERROR_LOCK_VIOLATION:
      return NS_ERROR_FILE_ACCESS_DENIED;
    default:
      return NS_ERROR_FAILURE;
  }
}

static constexpr auto kLongPrefix = u"\\\\?\\"_ns;

// Microseconds since 1970, from a FILETIME's 100 ns units since 1601.
static int64_t Microseconds(const LARGE_INTEGER& aTime) {
  return aTime.QuadPart / 10 - 11644473600000000LL;
}

// Opening a path through a link to a network share makes Windows offer that
// host the user's credentials, so each entry is read from the drive down
// before the path is opened. FindFirstFileW reads an entry from its directory
// without following it. A reparse point that keeps a file where it is, a
// deduplicated file or a cloud provider's placeholder, is no link.
static nsresult WalkFindsNoLink(const nsString& aPath) {
  int32_t at = 2;
  while (at != kNotFound) {
    at = aPath.FindChar(u'\\', at + 1);
    nsAutoString entry(
        Substring(aPath, 0, at == kNotFound ? aPath.Length() : uint32_t(at)));
    WIN32_FIND_DATAW data;
    HANDLE find = ::FindFirstFileW(entry.get(), &data);
    if (find == INVALID_HANDLE_VALUE) {
      return ErrorFor(::GetLastError());
    }
    ::FindClose(find);
    if (data.dwFileAttributes & FILE_ATTRIBUTE_REPARSE_POINT) {
      const DWORD tag = data.dwReserved0;
      if (tag != IO_REPARSE_TAG_DEDUP &&
          (tag & ~DWORD(IO_REPARSE_TAG_CLOUD_MASK)) != IO_REPARSE_TAG_CLOUD) {
        return kNotThatFile;
      }
    }
  }
  return NS_OK;
}

// The path Windows gives for the open file, which has every link followed,
// must be the path asked for with its short names spelled out and a drive
// letter made by subst replaced with the folder it stands for.
static bool IsAt(HANDLE aFile, const nsString& aPath) {
  wchar_t actual[4096];
  DWORD length = ::GetFinalPathNameByHandleW(
      aFile, actual, std::size(actual), FILE_NAME_NORMALIZED | VOLUME_NAME_DOS);
  if (!length || length >= std::size(actual)) {
    return false;
  }
  wchar_t spelled[4096];
  length = ::GetLongPathNameW(aPath.get(), spelled, std::size(spelled));
  if (!length || length >= std::size(spelled)) {
    return false;
  }
  nsAutoString expected(spelled);
  const wchar_t drive[] = {spelled[0], L':', L'\0'};
  wchar_t device[4096];
  if (::QueryDosDeviceW(drive, device, std::size(device))) {
    nsDependentString target(device);
    if (StringBeginsWith(target, u"\\??\\"_ns)) {
      nsAutoString folder(Substring(target, 4));
      folder.Trim("\\", false, true);
      expected = folder + Substring(expected, 2);
    }
  }
  nsDependentString found(actual);
  if (!StringBeginsWith(found, kLongPrefix)) {
    return false;
  }
  nsAutoString path(Substring(found, kLongPrefix.Length()));
  return ::CompareStringOrdinal(path.get(), path.Length(), expected.get(),
                                expected.Length(), TRUE) == CSTR_EQUAL;
}

static nsresult OpenRegularFile(const nsString& aPath, OpenedFile& aOpened) {
  nsAutoString path(aPath);
  if (StringBeginsWith(path, kLongPrefix)) {
    path.Cut(0, kLongPrefix.Length());
  }
  if (path.Length() < 4 || path[1] != u':' || path[2] != u'\\' ||
      path.FindCharInSet(u"*?<>\"") != kNotFound) {
    return kNotThatFile;
  }
  nsresult rv = WalkFindsNoLink(path);
  NS_ENSURE_SUCCESS(rv, rv);

  nsAutoHandle file(::CreateFileW(
      path.get(), GENERIC_READ,
      FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
      OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr));
  if (file.get() == INVALID_HANDLE_VALUE) {
    return ErrorFor(::GetLastError());
  }
  BY_HANDLE_FILE_INFORMATION info;
  FILE_BASIC_INFO basic;
  if (::GetFileType(file) != FILE_TYPE_DISK ||
      !::GetFileInformationByHandle(file, &info) ||
      (info.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) ||
      !IsAt(file, path)) {
    return kNotThatFile;
  }
  if (!::GetFileInformationByHandleEx(file, FileBasicInfo, &basic,
                                      sizeof(basic))) {
    return ErrorFor(::GetLastError());
  }
  FileIdentity& identity = aOpened.mIdentity;
  FILE_ID_INFO id;
  if (::GetFileInformationByHandleEx(file, FileIdInfo, &id, sizeof(id))) {
    identity.mVolume = id.VolumeSerialNumber;
    static_assert(sizeof(id.FileId) == sizeof(identity.mId));
    memcpy(identity.mId.data(), &id.FileId, sizeof(id.FileId));
  } else {
    // A FAT volume has only the 64-bit index.
    identity.mVolume = info.dwVolumeSerialNumber;
    const uint64_t index =
        uint64_t(info.nFileIndexHigh) << 32 | info.nFileIndexLow;
    memcpy(identity.mId.data(), &index, sizeof(index));
  }
  identity.mCreated = basic.CreationTime.QuadPart;
  aOpened.mSize = int64_t(info.nFileSizeHigh) << 32 | info.nFileSizeLow;
  aOpened.mLastModified = Microseconds(basic.LastWriteTime);

  aOpened.mFD = PR_ImportFile(PROsfd(file.get()));
  if (!aOpened.mFD) {
    return NS_ERROR_OUT_OF_MEMORY;
  }
  file.disown();
  return NS_OK;
}

#else

static nsresult ErrorFor(int aError) {
  switch (aError) {
    case ENOENT:
    case ENOTDIR:
      return NS_ERROR_FILE_NOT_FOUND;
    case EACCES:
    case EPERM:
      return NS_ERROR_FILE_ACCESS_DENIED;
    case ELOOP:
      return kNotThatFile;
    default:
      return NS_ERROR_FAILURE;
  }
}

#  if defined(XP_LINUX)
// Linux has no flag for open() that refuses a link in the middle of a path,
// so the kernel's own name for the open file is compared with the path.
static bool IsAt(int aFD, const nsCString& aPath) {
  char actual[PATH_MAX];
  const nsPrintfCString link("/proc/self/fd/%d", aFD);
  const ssize_t length = ::readlink(link.get(), actual, sizeof(actual));
  return length > 0 && size_t(length) < sizeof(actual) &&
         aPath.Equals(nsDependentCSubstring(actual, size_t(length)));
}

// Through syscall(), because glibc's statx() is newer than the oldest glibc
// Sval runs on.
static int64_t CreatedAt(int aFD) {
#    if defined(SYS_statx) && defined(STATX_BTIME)
  struct statx info{};
  if (::syscall(SYS_statx, aFD, "", AT_EMPTY_PATH, STATX_BTIME, &info) == 0 &&
      (info.stx_mask & STATX_BTIME)) {
    return info.stx_btime.tv_sec * 1000000000LL + info.stx_btime.tv_nsec;
  }
#    endif
  return 0;
}
#  endif

static nsresult OpenRegularFile(const nsString& aPath, OpenedFile& aOpened) {
  const NS_ConvertUTF16toUTF8 path(aPath);
  // O_NONBLOCK keeps a pipe put at the path from holding the thread. It does
  // nothing to a regular file.
  int flags = O_RDONLY | O_CLOEXEC | O_NONBLOCK;
#  if defined(XP_MACOSX)
  flags |= O_NOFOLLOW_ANY;
#  else
  flags |= O_NOFOLLOW;
#  endif
  int fd;
  do {
    fd = ::open(path.get(), flags);
  } while (fd < 0 && errno == EINTR);
  if (fd < 0) {
    return ErrorFor(errno);
  }
  auto close = MakeScopeExit([&] { ::close(fd); });

  struct stat info{};
  if (::fstat(fd, &info) != 0) {
    return ErrorFor(errno);
  }
  if (!S_ISREG(info.st_mode)) {
    return kNotThatFile;
  }
  FileIdentity& identity = aOpened.mIdentity;
#  if defined(XP_MACOSX)
  const struct timespec& modified = info.st_mtimespec;
  identity.mCreated = info.st_birthtimespec.tv_sec * 1000000000LL +
                      info.st_birthtimespec.tv_nsec;
#  elif defined(XP_LINUX)
  if (!IsAt(fd, path)) {
    return kNotThatFile;
  }
  const struct timespec& modified = info.st_mtim;
  identity.mCreated = CreatedAt(fd);
#  else
#    error "SvalCheckedFiles needs a way to refuse a path through a link"
#  endif
  identity.mVolume = uint64_t(info.st_dev);
  const uint64_t inode = info.st_ino;
  memcpy(identity.mId.data(), &inode, sizeof(inode));
  aOpened.mSize = info.st_size;
  aOpened.mLastModified =
      modified.tv_sec * 1000000LL + modified.tv_nsec / 1000;

  aOpened.mFD = PR_ImportFile(PROsfd(fd));
  if (!aOpened.mFD) {
    return NS_ERROR_OUT_OF_MEMORY;
  }
  close.release();
  return NS_OK;
}

#endif

class CheckedFile final : public nsISvalCheckedFile {
 public:
  NS_DECL_THREADSAFE_ISUPPORTS
  NS_DECL_NSISVALCHECKEDFILE

  using Callback = nsMainThreadPtrHandle<nsISvalFileReplacedCallback>;

  CheckedFile(const nsAString& aPath, const Callback& aCallback)
      : mPath(aPath), mCallback(aCallback) {}

  // Opens the file for the first time, off the main thread, and records what
  // it is.
  nsresult Check() {
    MOZ_ASSERT(!NS_IsMainThread());
    nsresult rv = NS_NewLocalFile(mPath, getter_AddRefs(mFile));
    NS_ENSURE_SUCCESS(rv, rv);
    OpenedFile opened;
    rv = OpenRegularFile(mPath, opened);
    if (NS_SUCCEEDED(rv)) {
      mIdentity = opened.mIdentity;
      PR_Close(opened.mFD);
    }
    return rv;
  }

  // Opens the file if it is still the one that was checked, on any thread.
  nsresult Open(OpenedFile& aOpened) const {
    nsresult rv = OpenRegularFile(mPath, aOpened);
    if (NS_SUCCEEDED(rv) && !(aOpened.mIdentity == mIdentity)) {
      PR_Close(aOpened.mFD);
      aOpened.mFD = nullptr;
      rv = kNotThatFile;
    }
    return rv;
  }

  // Tells the callback, once, that a page's read found the file replaced.
  void SayReplaced() {
    if (mSaid.exchange(true)) {
      return;
    }
    NS_DispatchToMainThread(NS_NewRunnableFunction(
        "sval::CheckedFile::SayReplaced", [self = RefPtr{this}] {
          if (self->mCallback) {
            self->mCallback->OnReplaced();
          }
        }));
  }

  nsIFile* File() const { return mFile; }

 private:
  ~CheckedFile() = default;

  const nsString mPath;
  const Callback mCallback;
  // Both are set by Check(), before any other thread has this object.
  nsCOMPtr<nsIFile> mFile;
  FileIdentity mIdentity;
  Atomic<bool> mSaid{false};
};

NS_IMPL_ISUPPORTS(CheckedFile, nsISvalCheckedFile)

// Gecko's file stream, which opens the file as it is first read and again for
// each clone, through CheckedFile::Open.
class CheckedFileStream final : public nsFileInputStream {
 public:
  explicit CheckedFileStream(CheckedFile* aFile) : mChecked(aFile) {}

  static nsresult Create(CheckedFile* aFile, nsIInputStream** aResult) {
    RefPtr<CheckedFileStream> stream = new CheckedFileStream(aFile);
    nsresult rv = stream->Init(
        aFile->File(), PR_RDONLY, 0,
        nsIFileInputStream::DEFER_OPEN | nsIFileInputStream::CLOSE_ON_EOF |
            nsIFileInputStream::REOPEN_ON_REWIND);
    NS_ENSURE_SUCCESS(rv, rv);
    stream.forget(aResult);
    return NS_OK;
  }

  NS_IMETHOD Clone(nsIInputStream** aResult) override {
    return Create(mChecked, aResult);
  }

 private:
  ~CheckedFileStream() override = default;

  nsresult DoOpen() override {
    MOZ_ASSERT(!mFD);
    CleanUpOpen();
    OpenedFile opened;
    nsresult rv = mChecked->Open(opened);
    if (NS_FAILED(rv)) {
      if (rv == kNotThatFile) {
        mChecked->SayReplaced();
        rv = NS_ERROR_FILE_ACCESS_DENIED;
      }
      mState = eError;
      mErrorValue = rv;
      return rv;
    }
    mFD = opened.mFD;
    mState = eOpened;
    return NS_OK;
  }

  const RefPtr<CheckedFile> mChecked;
};

using PromiseHandle = nsMainThreadPtrHandle<dom::Promise>;

static already_AddRefed<dom::Promise> MakePromise(JSContext* aCx,
                                                  ErrorResult& aRv) {
  nsIGlobalObject* global = xpc::CurrentNativeGlobal(aCx);
  if (NS_WARN_IF(!global)) {
    aRv.Throw(NS_ERROR_UNEXPECTED);
    return nullptr;
  }
  return dom::Promise::Create(global, aRv);
}

NS_IMETHODIMP
CheckedFile::MakeFile(const nsAString& aType, JSContext* aCx,
                      dom::Promise** aResult) {
  MOZ_ASSERT(NS_IsMainThread());
  ErrorResult error;
  RefPtr<dom::Promise> promise = MakePromise(aCx, error);
  if (error.Failed()) {
    return error.StealNSResult();
  }
  PromiseHandle handle(
      new nsMainThreadPtrHolder<dom::Promise>("CheckedFile", promise));
  nsresult rv = NS_DispatchBackgroundTask(
      NS_NewRunnableFunction(
          "sval::CheckedFile::MakeFile",
          [self = RefPtr{this}, handle, type = nsString(aType)] {
            OpenedFile opened;
            const nsresult rv = self->Open(opened);
            if (NS_SUCCEEDED(rv)) {
              PR_Close(opened.mFD);
            }
            NS_DispatchToMainThread(NS_NewRunnableFunction(
                "sval::CheckedFile::MakeFile done",
                [self, handle, type, rv, size = opened.mSize,
                 modified = opened.mLastModified] {
                  if (rv == kNotThatFile) {
                    handle->MaybeResolve(JS::NullHandleValue);
                    return;
                  }
                  nsAutoString name;
                  nsCOMPtr<nsIInputStream> stream;
                  nsresult made = rv;
                  if (NS_SUCCEEDED(made)) {
                    made = self->mFile->GetLeafName(name);
                  }
                  if (NS_SUCCEEDED(made)) {
                    made = CheckedFileStream::Create(self,
                                                     getter_AddRefs(stream));
                  }
                  if (NS_FAILED(made)) {
                    handle->MaybeReject(made);
                    return;
                  }
                  RefPtr<dom::BlobImpl> impl = dom::StreamBlobImpl::Create(
                      stream.forget(), name, type, modified, size,
                      u"StreamBlobImpl"_ns);
                  RefPtr<dom::File> file =
                      dom::File::Create(handle->GetParentObject(), impl);
                  if (!file) {
                    handle->MaybeReject(NS_ERROR_FAILURE);
                    return;
                  }
                  handle->MaybeResolve(file);
                }));
          }),
      NS_DISPATCH_EVENT_MAY_BLOCK);
  NS_ENSURE_SUCCESS(rv, rv);
  promise.forget(aResult);
  return NS_OK;
}

NS_IMPL_ISUPPORTS(CheckedFiles, nsISvalCheckedFiles)

NS_IMETHODIMP
CheckedFiles::Check(const nsAString& aPath,
                    nsISvalFileReplacedCallback* aCallback, JSContext* aCx,
                    dom::Promise** aResult) {
  MOZ_ASSERT(NS_IsMainThread());
  ErrorResult error;
  RefPtr<dom::Promise> promise = MakePromise(aCx, error);
  if (error.Failed()) {
    return error.StealNSResult();
  }
  PromiseHandle handle(
      new nsMainThreadPtrHolder<dom::Promise>("CheckedFiles", promise));
  auto file = MakeRefPtr<CheckedFile>(
      aPath, CheckedFile::Callback(
                 new nsMainThreadPtrHolder<nsISvalFileReplacedCallback>(
                     "CheckedFiles", aCallback)));
  nsresult rv = NS_DispatchBackgroundTask(
      NS_NewRunnableFunction(
          "sval::CheckedFiles::Check",
          [file, handle] {
            const nsresult rv = file->Check();
            NS_DispatchToMainThread(NS_NewRunnableFunction(
                "sval::CheckedFiles::Check done", [file, handle, rv] {
                  if (NS_FAILED(rv)) {
                    handle->MaybeReject(rv);
                    return;
                  }
                  handle->MaybeResolve(nsCOMPtr<nsISvalCheckedFile>(file));
                }));
          }),
      NS_DISPATCH_EVENT_MAY_BLOCK);
  NS_ENSURE_SUCCESS(rv, rv);
  promise.forget(aResult);
  return NS_OK;
}

}  // namespace mozilla::sval
