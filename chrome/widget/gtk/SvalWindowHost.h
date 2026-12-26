/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalWindowHost_h_
#define SvalWindowHost_h_

#include <stdint.h>

#include <utility>

#include "Units.h"
#include "mozilla/LookAndFeel.h"
#include "mozilla/Maybe.h"
#include "mozilla/RefPtr.h"
#include "mozilla/TimeStamp.h"
#include "mozilla/widget/SvalWindowProtocol.h"
#include "nsColor.h"
#include "nsString.h"
#include "nsTArray.h"

struct gfxFontStyle;
typedef struct _cairo_font_options cairo_font_options_t;

namespace mozilla::widget {

class DRMFormat;
class SvalHostedWidget;

// The engine's end of its socket to sval-window, the GTK 4 application that
// shows what it draws. Sval is hosted when that application started it.
class SvalWindowHost final {
 public:
  // Any thread, and true in Sval's child processes too.
  static bool IsHosted();

  // Main thread. The popup of aWindow's that is in front at a point of the
  // screen, or null.
  static SvalHostedWidget* PopupAt(const SvalHostedWidget* aWindow,
                                   const LayoutDeviceIntPoint& aPoint);
  // Main thread. Names aWidget to the window from here to Remove.
  static uint32_t Add(SvalHostedWidget* aWidget);
  static void Remove(uint32_t aView);

  // Any thread. The window takes its own copy of aFd.
  static void Send(const Msg& aMsg, int aFd = -1);

  // Any thread. The buffer layouts the window can show, waiting for the
  // window to name them.
  static RefPtr<DRMFormat> BufferFormat();

  // Any thread. A buffer is the window's from the frame that carries it to
  // its release. Ids are never used twice.
  static uint32_t NewBufferId();
  static void GiveBuffer(uint32_t aBuffer);
  static bool WindowHasBuffer(uint32_t aBuffer);

  // A window waits for its picture at each new size, from BeginResize, on the
  // main thread, to the EndResize of the compositor that sends it. Every
  // picture takes the desktop a whole refresh, so meanwhile the pictures no
  // one would miss are put off (HoldsPictures): one at the old size, and for
  // a moment after each size one that only brings a web page up to date,
  // which the next size brings along. SizePainted names the drawing of the
  // window at the new size, and SceneBuilt the one the scene holds.
  static void BeginResize();
  static void SizePainted(uint32_t aEpoch);
  static void SceneBuilt(uint32_t aEpoch);
  static bool IsResizing();
  static bool HoldsPictures();
  static void EndResize();

  // Any thread. aNext, the engine's own time for its next picture, moved a step
  // toward when the window starts to draw. A picture made from then on is done
  // well before the window draws again. One made at any other time can come as
  // the window draws, and then two come between two draws and the next has
  // none. The engine keeps its own time while the window draws nothing.
  static TimeStamp TowardWindowClock(const TimeStamp& aNext);

  // Main thread. What the desktop's settings say, or false for what they
  // leave to Gecko.
  static bool Look(LookAndFeel::IntID aID, int32_t& aResult);
  static bool Look(LookAndFeel::FloatID aID, float& aResult);
  static bool LookFont(nsString& aName, gfxFontStyle& aStyle);
  static nsCString IconTheme();
  static bool HasTouchscreen();

  // Main thread. A screen reader started while Sval runs.
  static void StartAccessibility();

  // Main thread. The screen a window opens on, in device pixels.
  static LayoutDeviceIntSize FirstScreen();
  // Hands Gecko the screens the windows are on, and their highest rate.
  static void RefreshScreens();
  // The desktop's leave to bring another application forward, or nothing.
  // Waits for the desktop a moment.
  static nsCString ActivationToken();
  // Holds the screen on while any caller does.
  static void KeepAwake(bool aOn);
  // What the desktop does on a click of a title bar, a CLICK_.
  static int32_t TitlebarClick(bool aDouble);
  // How the desktop draws letters. The caller frees it.
  static cairo_font_options_t* FontOptions();
  static Maybe<nscolor> AccentColor();
  // Frames a second to draw, or 0 before a screen is known.
  static int FrameRate();

  // Main thread. Clipboards are CLIPBOARD_ numbers, and data goes by type.
  using ClipboardItem = std::pair<nsCString, nsCString>;
  static void SetClipboard(uint32_t aWhich,
                           const nsTArray<ClipboardItem>& aItems);
  // Hands over data that a later message uses, and returns its types.
  static nsTArray<nsCString> AddToClipboard(
      uint32_t aWhich, const nsTArray<ClipboardItem>& aItems);
  // A file in memory for Send, which the caller closes, or -1.
  static int MakeFile(const nsACString& aData);
  static nsTArray<nsCString> ClipboardTypes(uint32_t aWhich);
  // Goes up each time the clipboard is filled.
  static int32_t ClipboardChanges(uint32_t aWhich);
  // Waits for the application that filled it. aTypes holds the types that
  // will do, one to a line.
  static bool ReadClipboard(uint32_t aWhich, const nsACString& aTypes,
                            nsCString& aData);

 private:
  static void Start();
  static void WaitForWindow();
  static Msg CurrentLook();
  static void Read();
  MOZ_CAN_RUN_SCRIPT_BOUNDARY static void Handle(const Msg& aMsg);
};

}  // namespace mozilla::widget

#endif
