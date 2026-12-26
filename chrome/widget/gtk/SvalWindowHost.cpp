/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalWindowHost.h"

#include <cairo.h>
#include <gio/gio.h>

#include <dlfcn.h>
#include <fcntl.h>
#include <stdlib.h>
#include <sys/stat.h>
#include <sys/syscall.h>

#include <algorithm>
#include <cmath>
#include <map>
#include <mutex>
#include <set>
#include <thread>

#include "DMABufDevice.h"
#include "DMABufFormats.h"
#include "SvalDialog.h"
#include "SvalDragService.h"
#include "SvalHostedWidget.h"
#include "SvalOmarchyTheme.h"
#include "mozilla/Atomics.h"
#include "mozilla/Components.h"
#include "mozilla/Monitor.h"
#include "mozilla/StaticMutex.h"
#include "mozilla/StaticPtr.h"
#include "mozilla/ServoStyleConsts.h"
#include "mozilla/ServoTypes.h"
#include "mozilla/gfx/Logging.h"
#include "mozilla/widget/ThemeChangeKind.h"
#include "gfxFontConstants.h"
#include "gfxFont.h"
#include "gfxPlatform.h"
#include "mozilla/StaticPrefs_widget.h"
#include "nsStyleConsts.h"
#include "mozilla/widget/Screen.h"
#include "mozilla/widget/ScreenManager.h"
#include "nsIAppStartup.h"
#include "nsIObserverService.h"
#include "mozilla/GRefPtr.h"
#include "mozilla/GUniquePtr.h"
#include "mozilla/Services.h"
#include "nsThreadUtils.h"
#include "nsXULAppAPI.h"

namespace mozilla::widget {

static int HostSocket() {
  static const int socket = [] {
    const char* number =
        XRE_IsParentProcess() ? getenv(SVAL_WINDOW_FD_ENV) : nullptr;
    const int fd = number ? atoi(number) : -1;
    // A child process would hold the window open after this one ends.
    if (fd >= 0 && fcntl(fd, F_SETFD, FD_CLOEXEC) != 0) {
      return -1;
    }
    return fd;
  }();
  return socket;
}

struct HostState {
  Monitor mMonitor MOZ_UNANNOTATED{"SvalWindowHost"};
  std::set<uint32_t> mGivenBuffers;
  RefPtr<DRMFormat> mFormat;
  bool mFormatComplete = false;
  bool mFormatFiltered = false;

  Msg mLook = {};
  Msg mScreen = {};

  struct Clipboard {
    nsTArray<nsCString> mTypes;
    int32_t mChanges = 0;
  };
  Clipboard mClipboards[CLIPBOARDS];
  int32_t mRead = 0;
  // The answer to mRead, with no file when there is no data.
  Maybe<int> mAnswer;
};

static HostState& State() {
  static HostState* state = new HostState();
  return *state;
}

// Main thread.
static std::map<uint32_t, SvalHostedWidget*>& Views() {
  static auto* views = new std::map<uint32_t, SvalHostedWidget*>();
  return *views;
}

bool SvalWindowHost::IsHosted() {
  if (XRE_IsParentProcess()) {
    return HostSocket() >= 0;
  }
  static const bool hosted = getenv(SVAL_WINDOW_FD_ENV) != nullptr;
  return hosted;
}

void SvalWindowHost::Start() {
  static std::once_flag once;
  std::call_once(once, [] {
    State();
    std::thread(Read).detach();
  });
}

uint32_t SvalWindowHost::Add(SvalHostedWidget* aWidget) {
  MOZ_ASSERT(NS_IsMainThread());
  static uint32_t sLast = 0;
  Views()[++sLast] = aWidget;
  Start();
  WatchOmarchyTheme();
  return sLast;
}

void SvalWindowHost::Remove(uint32_t aView) {
  MOZ_ASSERT(NS_IsMainThread());
  Views().erase(aView);
}

SvalHostedWidget* SvalWindowHost::PopupAt(const SvalHostedWidget* aWindow,
                                          const LayoutDeviceIntPoint& aPoint) {
  // A popup opened later has a higher number, and is in front.
  for (auto it = Views().rbegin(); it != Views().rend(); ++it) {
    SvalHostedWidget* widget = it->second;
    if (widget != aWindow && widget->Window() == aWindow &&
        widget->IsVisible() && widget->GetBounds().Contains(aPoint)) {
      return widget;
    }
  }
  return nullptr;
}

void SvalWindowHost::StartAccessibility() {
  for (const auto& [view, widget] : Views()) {
    widget->StartAccessibility();
  }
}

void SvalWindowHost::Send(const Msg& aMsg, int aFd) {
  (void)msg_send(HostSocket(), &aMsg, aFd);
}

uint32_t SvalWindowHost::NewBufferId() {
  static Atomic<uint32_t> sLast{0};
  return ++sLast;
}

void SvalWindowHost::GiveBuffer(uint32_t aBuffer) {
  MonitorAutoLock lock(State().mMonitor);
  State().mGivenBuffers.insert(aBuffer);
}

bool SvalWindowHost::WindowHasBuffer(uint32_t aBuffer) {
  MonitorAutoLock lock(State().mMonitor);
  return State().mGivenBuffers.count(aBuffer) > 0;
}

// A frame carries one descriptor, and some compressed layouts need one for
// each of several planes.
static bool HasOnePlane(uint32_t aFourcc, uint64_t aModifier) {
  static const auto planeCount = [] {
    void* gbm = dlopen("libgbm.so.1", RTLD_LAZY | RTLD_LOCAL);
    return gbm ? reinterpret_cast<int (*)(gbm_device*, uint32_t, uint64_t)>(
                     dlsym(gbm, "gbm_device_get_format_modifier_plane_count"))
               : nullptr;
  }();
  DMABufDeviceLock device;
  return planeCount && planeCount(device, aFourcc, aModifier) == 1;
}

// Until the window has said what it says once, as it starts.
void SvalWindowHost::WaitForWindow() {
  Start();
  auto& state = State();
  MonitorAutoLock lock(state.mMonitor);
  const TimeStamp deadline = TimeStamp::Now() + TimeDuration::FromSeconds(10);
  while (!state.mFormatComplete && TimeStamp::Now() < deadline) {
    lock.Wait(TimeDuration::FromMilliseconds(100));
  }
}

RefPtr<DRMFormat> SvalWindowHost::BufferFormat() {
  WaitForWindow();
  auto& state = State();
  MonitorAutoLock lock(state.mMonitor);
  if (!state.mFormat) {
    gfxCriticalNote << "The window named no buffer layouts";
    return nullptr;
  }
  if (!state.mFormatFiltered) {
    state.mFormatFiltered = true;
    const uint32_t fourcc = state.mFormat->GetFormat();
    state.mFormat->GetModifiers()->RemoveElementsBy(
        [&](uint64_t aModifier) { return !HasOnePlane(fourcc, aModifier); });
  }
  return state.mFormat;
}

// ---- Resizing

// How long after one size the next is expected, while a window is dragged.
static constexpr double kNextSizeMs = 50;
// A window whose picture does not come is drawn as usual.
static constexpr double kPictureMs = 100;

struct Resize {
  bool mWaiting = false;
  TimeStamp mBegan;
  TimeStamp mEnded;
  // The window's drawing at the new size, once there is one, and whether the
  // scene has it.
  Maybe<uint32_t> mEpoch;
  bool mBuilt = false;
};
static StaticMutex sResizeMutex;
static Resize sResize MOZ_GUARDED_BY(sResizeMutex);

void SvalWindowHost::BeginResize() {
  StaticMutexAutoLock lock(sResizeMutex);
  sResize.mWaiting = true;
  sResize.mBegan = TimeStamp::Now();
  sResize.mEpoch.reset();
  sResize.mBuilt = false;
}

void SvalWindowHost::SizePainted(uint32_t aEpoch) {
  StaticMutexAutoLock lock(sResizeMutex);
  if (sResize.mWaiting && !sResize.mEpoch) {
    sResize.mEpoch = Some(aEpoch);
  }
}

void SvalWindowHost::SceneBuilt(uint32_t aEpoch) {
  StaticMutexAutoLock lock(sResizeMutex);
  if (sResize.mEpoch && aEpoch >= *sResize.mEpoch) {
    sResize.mBuilt = true;
  }
}

bool SvalWindowHost::IsResizing() {
  StaticMutexAutoLock lock(sResizeMutex);
  return sResize.mWaiting;
}

bool SvalWindowHost::HoldsPictures() {
  StaticMutexAutoLock lock(sResizeMutex);
  const TimeStamp now = TimeStamp::Now();
  if (sResize.mWaiting) {
    return !sResize.mBuilt &&
           (now - sResize.mBegan).ToMilliseconds() < kPictureMs;
  }
  return sResize.mEnded &&
         (now - sResize.mEnded).ToMilliseconds() < kNextSizeMs;
}

void SvalWindowHost::EndResize() {
  StaticMutexAutoLock lock(sResizeMutex);
  if (sResize.mWaiting) {
    sResize.mWaiting = false;
    sResize.mEnded = TimeStamp::Now();
  }
}

// ---- The desktop's look

Msg SvalWindowHost::CurrentLook() {
  // Gecko asks before its graphics start, which BufferFormat needs.
  WaitForWindow();
  MonitorAutoLock lock(State().mMonitor);
  return State().mLook;
}

bool SvalWindowHost::Look(LookAndFeel::IntID aID, int32_t& aResult) {
  using IntID = LookAndFeel::IntID;
  const Msg look = CurrentLook();
  if (look.type != MSG_LOOK) {
    return false;
  }
  switch (aID) {
    case IntID::SystemUsesDarkTheme:
      aResult = !!(look.state & LOOK_DARK);
      return true;
    case IntID::UseAccessibilityTheme:
    case IntID::PrefersReducedTransparency:
      aResult = !!(look.state & LOOK_MORE_CONTRAST);
      return true;
    case IntID::PrefersReducedMotion:
      aResult = !!(look.state & LOOK_LESS_MOTION);
      return true;
    case IntID::WindowsMica:
      aResult = !!(look.state & LOOK_BLUR);
      return true;
    case IntID::GTKCSDAvailable:
    case IntID::GTKCSDTransparencyAvailable:
      aResult = 1;
      return true;
    case IntID::GTKCSDReversedPlacement:
      aResult = !!(look.state & LOOK_BUTTONS_FIRST);
      return true;
    case IntID::GTKCSDMinimizeButton:
      aResult = look.width >= 0;
      return true;
    case IntID::GTKCSDMaximizeButton:
      aResult = look.height >= 0;
      return true;
    case IntID::GTKCSDCloseButton:
      aResult = look.count >= 0;
      return true;
    case IntID::GTKCSDMinimizeButtonPosition:
      aResult = std::max(0, look.width);
      return true;
    case IntID::GTKCSDMaximizeButtonPosition:
      aResult = std::max(0, look.height);
      return true;
    case IntID::GTKCSDCloseButtonPosition:
      aResult = std::max(0, look.count);
      return true;
    case IntID::TitlebarRadius:
      // GTK rounds the whole window.
      aResult = 0;
      return true;
    case IntID::MenuBarDrag:
    case IntID::AllowOverlayScrollbarsOverlap:
    case IntID::ScrollbarDisplayOnMouseMove:
      aResult = 1;
      return true;
    case IntID::UseOverlayScrollbars:
      aResult = !!(look.state & LOOK_OVERLAY_SCROLLBARS);
      return true;
    case IntID::ScrollbarFadeBeginDelay:
      aResult = 1000;
      return true;
    case IntID::ScrollbarFadeDuration:
      aResult = 400;
      return true;
    case IntID::ContextMenuOffsetVertical:
    case IntID::ContextMenuOffsetHorizontal:
      aResult = 2;
      return true;
    case IntID::PrimaryPointerCapabilities:
    case IntID::AllPointerCapabilities:
      aResult =
          int32_t(PointerCapabilities::Fine | PointerCapabilities::Hover);
      if (aID == IntID::AllPointerCapabilities && (look.state & LOOK_TOUCH)) {
        aResult |= int32_t(PointerCapabilities::Coarse);
      }
      return true;
    case IntID::SwipeAnimationEnabled:
      aResult = 1;
      return true;
    case IntID::CaretBlinkTime:
      aResult = std::max(0, look.look.blink_time);
      return true;
    case IntID::CaretBlinkCount:
      // A whole blink is off and on again.
      aResult = look.look.blink_time > 0
                    ? std::max(1, int32_t(std::ceil(
                                      look.look.blink_timeout * 500.0 /
                                      look.look.blink_time)))
                    : -1;
      return true;
    case IntID::DragThresholdX:
    case IntID::DragThresholdY:
      aResult = std::max(1, look.look.drag_threshold);
      return true;
    case IntID::HideCursorWhileTyping:
      aResult = StaticPrefs::widget_gtk_hide_pointer_while_typing_enabled();
      return true;
    case IntID::SpellCheckerUnderlineStyle:
      aResult = int32_t(StyleTextDecorationStyle::Wavy);
      return true;
    default:
      return false;
  }
}

int32_t SvalWindowHost::TitlebarClick(bool aDouble) {
  const Msg look = CurrentLook();
  return aDouble ? look.look.double_click : look.look.middle_click;
}

Maybe<nscolor> SvalWindowHost::AccentColor() {
  const Msg look = CurrentLook();
  if (look.type != MSG_LOOK || look.look.accent < 0) {
    return Nothing();
  }
  const uint32_t c = uint32_t(look.look.accent);
  return Some(NS_RGB(uint8_t(c >> 16), uint8_t(c >> 8), uint8_t(c)));
}

cairo_font_options_t* SvalWindowHost::FontOptions() {
  const Msg msg = CurrentLook();
  const LookInfo& look = msg.look;
  if (msg.type != MSG_LOOK) {
    return nullptr;
  }
  static constexpr cairo_hint_style_t kStyles[] = {
      CAIRO_HINT_STYLE_NONE, CAIRO_HINT_STYLE_SLIGHT, CAIRO_HINT_STYLE_MEDIUM,
      CAIRO_HINT_STYLE_FULL};
  static constexpr cairo_subpixel_order_t kOrders[] = {
      CAIRO_SUBPIXEL_ORDER_RGB, CAIRO_SUBPIXEL_ORDER_BGR,
      CAIRO_SUBPIXEL_ORDER_VRGB, CAIRO_SUBPIXEL_ORDER_VBGR};
  cairo_font_options_t* options = cairo_font_options_create();
  if (look.hinting == 0) {
    cairo_font_options_set_hint_style(options, CAIRO_HINT_STYLE_NONE);
  } else if (look.hinting == 1 && look.hint_style >= 0 && look.hint_style < 4) {
    cairo_font_options_set_hint_style(options, kStyles[look.hint_style]);
  }
  if (look.antialias == 0) {
    cairo_font_options_set_antialias(options, CAIRO_ANTIALIAS_NONE);
  } else if (look.antialias == 1) {
    const bool subpixel = look.subpixel > 0 && look.subpixel < 5;
    cairo_font_options_set_antialias(
        options, subpixel ? CAIRO_ANTIALIAS_SUBPIXEL : CAIRO_ANTIALIAS_GRAY);
    if (subpixel) {
      cairo_font_options_set_subpixel_order(options,
                                            kOrders[look.subpixel - 1]);
    }
  }
  return options;
}

bool SvalWindowHost::HasTouchscreen() {
  return CurrentLook().state & LOOK_TOUCH;
}

bool SvalWindowHost::Look(LookAndFeel::FloatID aID, float& aResult) {
  const Msg look = CurrentLook();
  if (look.type != MSG_LOOK ||
      aID != LookAndFeel::FloatID::TextScaleFactor) {
    return false;
  }
  aResult = float(look.x);
  return true;
}

bool SvalWindowHost::LookFont(nsString& aName, gfxFontStyle& aStyle) {
  const Msg look = CurrentLook();
  if (look.type != MSG_LOOK || look.y <= 0) {
    return false;
  }
  aStyle.style = FontSlantStyle::NORMAL;
  aStyle.weight = FontWeight::FromInt(std::max(1, look.look.font_weight));
  aStyle.stretch = FontStretch::NORMAL;
  aStyle.size = float(look.y);
  aStyle.systemFont = true;
  const nsDependentCString text(look.text);
  CopyUTF8toUTF16(Substring(text, 0, std::max(0, text.FindChar('\n'))), aName);
  return true;
}

// The window's last MSG_FRAME_CLOCK, in microseconds.
static Atomic<int64_t> sDrawsAt{0};
static Atomic<int64_t> sDrawsEvery{0};

TimeStamp SvalWindowHost::TowardWindowClock(const TimeStamp& aNext) {
  const double every = double(int64_t(sDrawsEvery)) / 1000.0;
  if (every <= 0) {
    return aNext;
  }
  const TimeStamp drew = TimeStamp::FromSystemTime(
      BaseTimeDurationPlatformUtils::TicksFromMilliseconds(
          double(int64_t(sDrawsAt)) / 1000.0));
  const double since = (aNext - drew).ToMilliseconds();
  // The rate is never exact, so an old time says nothing of the next one.
  if (since < 0 || since > 1000) {
    return aNext;
  }
  // How far past the nearest start aNext is, or before it when negative.
  const double off = since - std::round(since / every) * every;
  return aNext - TimeDuration::FromMilliseconds(std::clamp(off / 4, -1.0, 1.0));
}

static Atomic<int32_t> sFrameRate{0};

int SvalWindowHost::FrameRate() {
  if (const int32_t rate = sFrameRate) {
    return rate;
  }
  MonitorAutoLock lock(State().mMonitor);
  return State().mScreen.count;
}

void SvalWindowHost::RefreshScreens() {
  AutoTArray<RefPtr<Screen>, 2> screens;
  int32_t rate = 0;
  for (const auto& [view, widget] : Views()) {
    Screen* screen = widget->OwnScreen();
    if (!screen) {
      continue;
    }
    const bool known = std::any_of(
        screens.begin(), screens.end(), [&](const RefPtr<Screen>& aOther) {
          return aOther->GetRect() == screen->GetRect() &&
                 aOther->GetContentsScaleFactor() ==
                     screen->GetContentsScaleFactor();
        });
    if (!known) {
      screens.AppendElement(screen);
    }
    int32_t own = 0;
    screen->GetRefreshRate(&own);
    rate = std::max(rate, own);
  }
  if (screens.IsEmpty()) {
    return;
  }
  ScreenManager::Refresh(std::move(screens));
  if (rate != sFrameRate) {
    sFrameRate = rate;
    gfxPlatform::ReInitFrameRate(nullptr, nullptr);
  }
}

LayoutDeviceIntSize SvalWindowHost::FirstScreen() {
  WaitForWindow();
  MonitorAutoLock lock(State().mMonitor);
  const Msg& screen = State().mScreen;
  return {int32_t(std::lround(screen.width * screen.scale)),
          int32_t(std::lround(screen.height * screen.scale))};
}

nsCString SvalWindowHost::IconTheme() {
  const Msg look = CurrentLook();
  const nsDependentCString text(look.text);
  return nsCString(Substring(text, text.FindChar('\n') + 1));
}

// ---- The clipboards

static nsCString TakeFile(int aFd) {
  nsCString data;
  struct stat info;
  if (aFd >= 0 && fstat(aFd, &info) == 0 && info.st_size > 0 &&
      data.SetLength(info.st_size, fallible)) {
    size_t done = 0;
    while (done < data.Length()) {
      const ssize_t n = pread(aFd, data.BeginWriting() + done,
                              data.Length() - done, off_t(done));
      if (n <= 0) {
        data.Truncate(done);
        break;
      }
      done += size_t(n);
    }
  }
  if (aFd >= 0) {
    close(aFd);
  }
  return data;
}

// Through the system call, for the C library Sval builds against may not
// have the function.
int SvalWindowHost::MakeFile(const nsACString& aData) {
  const int fd = int(syscall(__NR_memfd_create, "sval", 1U /* MFD_CLOEXEC */));
  size_t done = 0;
  while (fd >= 0 && done < aData.Length()) {
    const ssize_t n =
        write(fd, aData.BeginReading() + done, aData.Length() - done);
    if (n <= 0) {
      close(fd);
      return -1;
    }
    done += size_t(n);
  }
  return fd;
}

nsTArray<nsCString> SvalWindowHost::AddToClipboard(
    uint32_t aWhich, const nsTArray<ClipboardItem>& aItems) {
  nsTArray<nsCString> types;
  for (const auto& [type, data] : aItems) {
    Msg msg = {.type = MSG_CLIPBOARD_ADD, .code = aWhich};
    if (type.Length() >= sizeof(msg.text)) {
      continue;
    }
    const int fd = MakeFile(data);
    if (fd < 0) {
      continue;
    }
    memcpy(msg.text, type.get(), type.Length() + 1);
    Send(msg, fd);
    close(fd);
    types.AppendElement(type);
  }
  return types;
}

void SvalWindowHost::SetClipboard(uint32_t aWhich,
                                  const nsTArray<ClipboardItem>& aItems) {
  nsTArray<nsCString> types = AddToClipboard(aWhich, aItems);
  Send({.type = MSG_CLIPBOARD_SET, .code = aWhich});
  MonitorAutoLock lock(State().mMonitor);
  auto& clipboard = State().mClipboards[aWhich];
  clipboard.mTypes = std::move(types);
  clipboard.mChanges++;
}

nsTArray<nsCString> SvalWindowHost::ClipboardTypes(uint32_t aWhich) {
  Start();
  MonitorAutoLock lock(State().mMonitor);
  return State().mClipboards[aWhich].mTypes.Clone();
}

int32_t SvalWindowHost::ClipboardChanges(uint32_t aWhich) {
  MonitorAutoLock lock(State().mMonitor);
  return State().mClipboards[aWhich].mChanges;
}

// Sends a question and waits up to aTimeout for its answer.
static bool Ask(Msg& aMsg, const TimeDuration& aTimeout, nsCString& aData) {
  auto& state = State();
  int fd = -1;
  {
    MonitorAutoLock lock(state.mMonitor);
    aMsg.count = ++state.mRead;
    state.mAnswer.reset();
    SvalWindowHost::Send(aMsg);
    const TimeStamp deadline = TimeStamp::Now() + aTimeout;
    while (!state.mAnswer) {
      const TimeDuration left = deadline - TimeStamp::Now();
      if (left <= TimeDuration()) {
        // A late answer is for no one.
        state.mRead++;
        return false;
      }
      lock.Wait(left);
    }
    fd = state.mAnswer.extract();
  }
  if (fd < 0) {
    return false;
  }
  aData = TakeFile(fd);
  return true;
}

bool SvalWindowHost::ReadClipboard(uint32_t aWhich, const nsACString& aTypes,
                                   nsCString& aData) {
  Start();
  Msg msg = {.type = MSG_CLIPBOARD_READ, .code = aWhich};
  if (aTypes.Length() >= sizeof(msg.text)) {
    return false;
  }
  memcpy(msg.text, aTypes.BeginReading(), aTypes.Length());
  // An application that never answers must not hold Sval for long.
  return Ask(msg, TimeDuration::FromSeconds(2), aData);
}

nsCString SvalWindowHost::ActivationToken() {
  Start();
  Msg msg = {.type = MSG_TOKEN};
  nsCString token;
  Ask(msg, TimeDuration::FromMilliseconds(500), token);
  return token;
}

void SvalWindowHost::KeepAwake(bool aOn) {
  static int32_t sHolds = 0;
  sHolds += aOn ? 1 : -1;
  if (sHolds == int32_t(aOn)) {
    Send({.type = MSG_KEEP_AWAKE, .down = aOn});
  }
}

void SvalWindowHost::Read() {
  auto& state = State();
  for (;;) {
    Msg msg;
    int fd = -1;
    if (msg_recv(HostSocket(), &msg, &fd, 0) < 0) {
      break;
    }
    if (msg.type == MSG_CLIPBOARD_OFFER && msg.code < CLIPBOARDS) {
      const nsCString list = TakeFile(fd);
      MonitorAutoLock lock(state.mMonitor);
      auto& clipboard = state.mClipboards[msg.code];
      clipboard.mTypes.Clear();
      for (const auto& type : list.Split('\n')) {
        if (!type.IsEmpty()) {
          clipboard.mTypes.AppendElement(type);
        }
      }
      clipboard.mChanges++;
      continue;
    }
    // The main thread waits for this one.
    if (msg.type == MSG_CLIPBOARD_DATA) {
      MonitorAutoLock lock(state.mMonitor);
      if (msg.count == state.mRead && !state.mAnswer) {
        state.mAnswer = Some(fd);
        lock.NotifyAll();
      } else if (fd >= 0) {
        close(fd);
      }
      continue;
    }
    if (msg.type == MSG_DIALOG_DONE) {
      NS_DispatchToMainThread(NS_NewRunnableFunction(
          "SvalDialog::OnAnswer", [id = msg.count, data = TakeFile(fd)] {
            SvalDialog::OnAnswer(id, data);
          }));
      continue;
    }
    if (msg.type == MSG_TEXT || msg.type == MSG_PREEDIT) {
      NS_DispatchToMainThread(NS_NewRunnableFunction(
          "SvalHostedWidget::OnText", [msg, data = TakeFile(fd)] {
            const auto view = Views().find(msg.view);
            if (view != Views().end()) {
              RefPtr<SvalHostedWidget> widget = view->second;
              widget->OnText(msg, data);
            }
          }));
      continue;
    }
    if (fd >= 0) {
      close(fd);
    }
    if (msg.type == MSG_LOOK) {
      bool changed;
      {
        MonitorAutoLock lock(state.mMonitor);
        changed = state.mFormatComplete;
        state.mLook = msg;
      }
      if (changed) {
        NS_DispatchToMainThread(
            NS_NewRunnableFunction("SvalWindowHost::Look", [] {
              LookAndFeel::NotifyChangedAllWindows(
                  ThemeChangeKind::StyleAndLayout);
            }));
      }
      continue;
    }
    if (msg.type == MSG_SCREEN && !msg.view) {
      MonitorAutoLock lock(state.mMonitor);
      state.mScreen = msg;
      continue;
    }
    if (msg.type == MSG_FRAME_CLOCK) {
      sDrawsAt = int64_t(msg.x);
      sDrawsEvery = int64_t(msg.y);
      continue;
    }
    // Buffers come back while the main thread is busy, or while it waits on
    // the render thread, which needs one.
    if (msg.type == MSG_RELEASE) {
      MonitorAutoLock lock(state.mMonitor);
      state.mGivenBuffers.erase(msg.buffer);
      continue;
    }
    if (msg.type == MSG_MODIFIER) {
      MonitorAutoLock lock(state.mMonitor);
      if (!msg.fourcc) {
        state.mFormatComplete = true;
        lock.NotifyAll();
      } else if (!state.mFormat) {
        state.mFormat = new DRMFormat(msg.fourcc, msg.modifier);
      } else if (!state.mFormat->IsFormatModifierSupported(msg.modifier)) {
        state.mFormat->AddModifier(msg.modifier);
      }
      continue;
    }
    NS_DispatchToMainThread(NS_NewRunnableFunction(
        "SvalWindowHost::Handle", [msg] { Handle(msg); }));
  }
  // The window is gone, and nothing can show what this process draws.
  NS_DispatchToMainThread(NS_NewRunnableFunction("SvalWindowHost::Gone", [] {
    if (nsCOMPtr<nsIAppStartup> startup = components::AppStartup::Service()) {
      bool userAllowedQuit = true;
      startup->Quit(nsIAppStartup::eForceQuit, 0, &userAllowedQuit);
    }
  }));
}

void SvalWindowHost::Handle(const Msg& aMsg) {
  if (aMsg.type == MSG_DRAG_DONE) {
    if (RefPtr<SvalDragService> service = SvalDragService::Get()) {
      service->OnDone(aMsg);
    }
    return;
  }
  const auto view = Views().find(aMsg.view);
  if (view == Views().end()) {
    return;
  }
  RefPtr<SvalHostedWidget> widget = view->second;
  widget->OnHostMessage(aMsg);
}

}  // namespace mozilla::widget
