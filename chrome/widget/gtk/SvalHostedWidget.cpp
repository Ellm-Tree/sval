/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalHostedWidget.h"

#include <gdk/gdkkeysyms-compat.h>
#include <gdk/gdkkeysyms.h>
#include <gtk/gtk.h>
#include <unistd.h>

#include <algorithm>

#include "GRefPtr.h"
#include "HeadlessCompositorWidget.h"
#include "NativeKeyBindings.h"
#include "SvalDragService.h"
#include "InputData.h"
#include "nsGTKToolkit.h"
#include "nsImageToPixbuf.h"
#include "SwipeTracker.h"
#include "UnitTransforms.h"
#include "mozilla/MiscEvents.h"
#include "mozilla/MouseEvents.h"
#include "mozilla/Preferences.h"
#include "mozilla/PresShell.h"
#include "mozilla/Services.h"
#include "mozilla/StaticPrefs_apz.h"
#include "mozilla/TextEventDispatcher.h"
#include "mozilla/TextEvents.h"
#include "mozilla/TextRange.h"
#include "mozilla/TextUtils.h"
#include "mozilla/WidgetUtils.h"
#include "mozilla/WritingModes.h"
#include "mozilla/TouchEvents.h"
#include "mozilla/layers/APZInputBridge.h"
#include "mozilla/layers/IAPZCTreeManager.h"
#include "mozilla/dom/WheelEventBinding.h"
#include "mozilla/widget/Screen.h"
#include "mozilla/widget/ScreenManager.h"
#include "nsIObserverService.h"
#include "nsIRollupListener.h"
#include "nsMenuPopupFrame.h"
#ifdef ACCESSIBILITY
#  include "mozilla/a11y/Platform.h"
#endif
#include "nsAppRunner.h"
#include "nsIWidgetListener.h"
#include "mozilla/XREAppData.h"

namespace mozilla::widget {

static bool IsLetterOrDigit(uint32_t aCharacter) {
  return aCharacter < 0x80 && IsAsciiAlphanumeric(char16_t(aCharacter));
}

// A shortcut is found by any character its key types alone or with Shift, in
// the layout in use or, where that has no Latin letters, in the one that does
// (KeymapWrapper::WillDispatchKeyboardEventInternal).
static void AddShortcutCharacters(WidgetKeyboardEvent& aEvent,
                                  const Msg& aMsg) {
  const KeyInfo& key = aMsg.key;
  if (!key.own) {
    return;
  }
  aEvent.SetCharCode(key.own);
  if (key.level > 1) {
    return;
  }
  if (key.plain || key.shifted) {
    aEvent.mAlternativeCharCodes.AppendElement(
        AlternativeCharCode(key.plain, key.shifted));
  }
  if (key.plain == '+' && key.shifted != '+') {
    aEvent.mAlternativeCharCodes.AppendElement(AlternativeCharCode(0, '+'));
  }
  const bool needsLatin =
      key.plain > 0xFF || key.shifted > 0xFF ||
      (key.plain < 0x80 && IsAsciiAlpha(char16_t(key.plain))) !=
          (key.shifted < 0x80 && IsAsciiAlpha(char16_t(key.shifted)));
  if (!needsLatin) {
    return;
  }
  const uint32_t latin = IsLetterOrDigit(key.latin) ? key.latin : 0;
  const uint32_t shifted =
      IsLetterOrDigit(key.latin_shifted) ? key.latin_shifted : 0;
  if (latin || shifted) {
    aEvent.mAlternativeCharCodes.AppendElement(
        AlternativeCharCode(latin, shifted));
  }
  const uint32_t held = aEvent.IsShift() ? shifted : latin;
  if (held && !aEvent.IsAlt() &&
      key.own == (aEvent.IsShift() ? key.shifted : key.plain)) {
    aEvent.SetCharCode(held);
  }
}

// Gecko asks this object about the native input method, whose work reaches
// it as finished text from GTK.
class SvalTextListener final : public TextEventDispatcherListener {
 public:
  NS_DECL_ISUPPORTS

  MOZ_CAN_RUN_SCRIPT_BOUNDARY
  NS_IMETHOD NotifyIME(TextEventDispatcher* aDispatcher,
                       const IMENotification& aNotification) override {
    const RefPtr<SvalHostedWidget> widget =
        static_cast<SvalHostedWidget*>(aDispatcher->GetWidget());
    switch (aNotification.mMessage) {
      case REQUEST_TO_COMMIT_COMPOSITION:
      case REQUEST_TO_CANCEL_COMPOSITION: {
        if (widget) {
          SvalWindowHost::Send(
              {.type = MSG_INPUT_RESET, .view = widget->Window()->SvalView()});
        }
        nsEventStatus status = nsEventStatus_eIgnore;
        const nsString empty;
        aDispatcher->CommitComposition(
            status, aNotification.mMessage == REQUEST_TO_CANCEL_COMPOSITION
                        ? &empty
                        : nullptr);
        return NS_OK;
      }
      case NOTIFY_IME_OF_FOCUS:
      case NOTIFY_IME_OF_SELECTION_CHANGE:
      case NOTIFY_IME_OF_POSITION_CHANGE:
      case NOTIFY_IME_OF_COMPOSITION_EVENT_HANDLED:
        if (widget) {
          widget->SendInputPlace();
        }
        return NS_OK;
      case NOTIFY_IME_OF_BLUR:
        return NS_OK;
      default:
        return NS_ERROR_NOT_IMPLEMENTED;
    }
  }
  NS_IMETHOD_(IMENotificationRequests) GetIMENotificationRequests() override {
    return IMENotificationRequests(IMENotificationRequest::PositionChange);
  }
  NS_IMETHOD_(void)
  OnRemovedFrom(TextEventDispatcher* aDispatcher) override {}
  NS_IMETHOD_(void)
  WillDispatchKeyboardEvent(TextEventDispatcher* aDispatcher,
                            WidgetKeyboardEvent& aEvent, uint32_t aIndex,
                            void* aData) override {
    if (aData) {
      AddShortcutCharacters(aEvent, *static_cast<const Msg*>(aData));
    }
  }

 private:
  virtual ~SvalTextListener() = default;
};

NS_IMPL_ISUPPORTS(SvalTextListener, TextEventDispatcherListener,
                  nsISupportsWeakReference)

SvalHostedWidget::SvalHostedWidget() : mTextListener(new SvalTextListener()) {}

SvalHostedWidget::~SvalHostedWidget() {
  if (mView) {
    SvalWindowHost::Remove(mView);
  }
}

nsresult SvalHostedWidget::Create(nsIWidget* aParent,
                                  const LayoutDeviceIntRect& aRect,
                                  const widget::InitData& aInitData) {
  MOZ_TRY(HeadlessWidget::Create(aParent, aRect, aInitData));
  mView = SvalWindowHost::Add(this);
#ifdef ACCESSIBILITY
  a11y::PreInit();
#endif
  if (IsPopupWindow() && aParent) {
    auto* parent = static_cast<SvalHostedWidget*>(aParent);
    mOver = parent->Window();
  }
  return NS_OK;
}

void SvalHostedWidget::Destroy() {
  if (mGone) {
    return;
  }
  mGone = true;
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  if (mView) {
    if (mShown) {
      SvalWindowHost::Send({.type = MSG_HIDE, .view = mView});
    }
    SvalWindowHost::Remove(mView);
  }
  HeadlessWidget::Destroy();
  mOver = nullptr;
}

SvalHostedWidget* SvalHostedWidget::Window() const {
  return mOver ? mOver->Window() : const_cast<SvalHostedWidget*>(this);
}

double SvalHostedWidget::Scale() const { return Window()->mScale; }

TextEventDispatcherListener*
SvalHostedWidget::GetNativeTextEventDispatcherListener() {
  return mTextListener;
}

static void SetText(Msg& aMsg, const nsACString& aText) {
  // Cut between characters.
  size_t length = std::min<size_t>(aText.Length(), sizeof(aMsg.text) - 1);
  while (length && length < aText.Length() &&
         (aText.CharAt(length) & 0xC0) == 0x80) {
    length--;
  }
  memcpy(aMsg.text, aText.BeginReading(), length);
  aMsg.text[length] = 0;
}

// ---- What Gecko asks for

void SvalHostedWidget::SendPlace() {
  if (!mShown || mBounds.IsEmpty()) {
    return;
  }
  const double scale = Scale();
  Msg msg = {.type = uint32_t(IsPopupWindow() ? MSG_POPUP : MSG_WINDOW),
             .view = mView,
             .parent = mOver ? mOver->Window()->mView : 0,
             .width = int32_t(std::lround(mBounds.width / scale)),
             .height = int32_t(std::lround(mBounds.height / scale)),
             .x = mBounds.x / scale,
             .y = mBounds.y / scale,
             .scale = scale,
             .count = int32_t(std::lround(mMargin / scale))};
  if (!IsPopupWindow()) {
    SetText(msg, mClass);
  }
  SvalWindowHost::Send(msg);
}

void SvalHostedWidget::Show(bool aState) {
  if (mGone || aState == mShown) {
    return;
  }
  mShown = aState;
  mVisible = aState;
  if (aState) {
    SendPlace();
    if (!IsPopupWindow()) {
      SendMinimum();
      SendTitle();
      if (mAskedMode != nsSizeMode_Normal) {
        SendSizeMode(nsSizeMode_Normal);
      }
    }
    SendBlur();
    SendOpaque();
    SendCursor();
    if (!IsPopupWindow()) {
      Present(std::exchange(mOpenInBackground, false));
    }
  } else {
    SvalWindowHost::Send({.type = MSG_HIDE, .view = mView});
    // Its buffers would stay for as long as the popup is kept for reuse.
    if (IsPopupWindow()) {
      DestroyLayerManager();
    }
  }
}

void SvalHostedWidget::Move(const DesktopPoint& aPoint) {
  // A window's place is the desktop's to choose.
  if (!IsPopupWindow()) {
    return;
  }
  const auto point =
      LayoutDeviceIntPoint::Round(aPoint * GetDesktopToDeviceScale());
  if (point != mBounds.TopLeft()) {
    MoveInternal(point.x, point.y);
    SendPlace();
  }
}

void SvalHostedWidget::Resize(const DesktopSize& aSize, bool aRepaint) {
  const auto size =
      LayoutDeviceIntSize::Round(aSize * GetDesktopToDeviceScale());
  if (size == mBounds.Size()) {
    return;
  }
  // A window on screen takes the size GTK gives it (OnSize).
  if (mShown && !IsPopupWindow()) {
    SvalWindowHost::Send({.type = MSG_WINDOW,
                          .view = mView,
                          .width = std::max({int32_t(std::lround(aSize.width)),
                                             mMinimum.width, 1}),
                          .height =
                              std::max({int32_t(std::lround(aSize.height)),
                                        mMinimum.height, 1})});
    return;
  }
  ResizeInternal(size.width, size.height, aRepaint);
  SendPlace();
  SendBlur();
}

void SvalHostedWidget::Resize(const DesktopRect& aRect, bool aRepaint) {
  Move(aRect.TopLeft());
  Resize(aRect.Size(), aRepaint);
}

void SvalHostedWidget::SetSizeMode(nsSizeMode aMode) {
  // The window answers later, so a second request is held against the first
  // too.
  if ((aMode == mAskedMode && aMode == mSizeMode) || IsPopupWindow()) {
    return;
  }
  const nsSizeMode was = mAskedMode;
  mAskedMode = aMode;
  if (mShown) {
    SendSizeMode(was);
  }
}

void SvalHostedWidget::SendSizeMode(nsSizeMode aWas) {
  switch (mAskedMode) {
    case nsSizeMode_Normal:
    case nsSizeMode_Maximized:
      if (aWas == nsSizeMode_Minimized) {
        Present();
      }
      if (aWas == nsSizeMode_Fullscreen) {
        SvalWindowHost::Send(
            {.type = MSG_FULLSCREEN, .view = mView, .down = 0});
      }
      SvalWindowHost::Send({.type = MSG_MAXIMIZE,
                            .view = mView,
                            .down = mAskedMode == nsSizeMode_Maximized});
      break;
    case nsSizeMode_Minimized:
      SvalWindowHost::Send({.type = MSG_MINIMIZE, .view = mView});
      break;
    case nsSizeMode_Fullscreen:
      SvalWindowHost::Send({.type = MSG_FULLSCREEN, .view = mView, .down = 1});
      break;
    default:
      break;
  }
}

nsresult SvalHostedWidget::MakeFullScreen(bool aFullScreen) {
  if (aFullScreen) {
    if (mAskedMode != nsSizeMode_Fullscreen) {
      mModeBeforeFullScreen = mAskedMode;
    }
    SetSizeMode(nsSizeMode_Fullscreen);
  } else {
    SetSizeMode(mModeBeforeFullScreen);
  }
  return NS_OK;
}

void SvalHostedWidget::SetSizeConstraints(const SizeConstraints& aConstraints) {
  HeadlessWidget::SetSizeConstraints(aConstraints);
  mMinimum = aConstraints.mMinSize;
  SendMinimum();
}

// The window knows a view from when it is first shown, so what Gecko sets
// before then goes with Show.
void SvalHostedWidget::SendMinimum() {
  if (mShown && !IsPopupWindow()) {
    SvalWindowHost::Send({.type = MSG_MINIMUM,
                          .view = mView,
                          .width = mMinimum.width,
                          .height = mMinimum.height});
  }
}

void SvalHostedWidget::SetMicaBackdrop(bool aEnabled) {
  mBlur = aEnabled;
  SendBlur();
}

void SvalHostedWidget::SetWindowShape(const WindowShape& aShape) {
  HeadlessWidget::SetWindowShape(aShape);
  mBlurRings.Clear();
  for (const auto& ring : aShape.mRings) {
    mBlurRings.AppendElement(ring.Clone());
  }
  SendBlur();
}

// A menu gives its window no shape, so its corners are named here
// (--sval-menu-radius).
static constexpr double kMenuRadius = 6.0;

void SvalHostedWidget::SendBlur() {
  if (!mShown) {
    return;
  }
  const double scale = Scale();
  if (!mBlurRings.IsEmpty()) {
    nsTArray<float> points;
    for (const auto& ring : mBlurRings) {
      points.AppendElement(float(ring.Length()));
      for (const auto& point : ring) {
        points.AppendElement(float(point.x.value / scale));
        points.AppendElement(float(point.y.value / scale));
      }
    }
    const int fd = SvalWindowHost::MakeFile(
        nsDependentCSubstring(reinterpret_cast<const char*>(points.Elements()),
                              points.Length() * sizeof(float)));
    if (fd >= 0) {
      SvalWindowHost::Send(
          {.type = MSG_BLUR, .view = mView, .down = mBlur}, fd);
      close(fd);
    }
    return;
  }
  LayoutDeviceRect rect;
  double radius = 0;
  if (IsPopupWindow()) {
    rect = LayoutDeviceRect(LayoutDeviceIntRect(LayoutDeviceIntPoint(),
                                                mBounds.Size()));
    rect.Deflate(float(mMargin));
    radius = kMenuRadius;
  }
  SvalWindowHost::Send({.type = MSG_BLUR,
                        .view = mView,
                        .width = int32_t(std::lround(rect.width / scale)),
                        .height = int32_t(std::lround(rect.height / scale)),
                        .x = rect.x / scale,
                        .y = rect.y / scale,
                        .scale = radius,
                        .down = mBlur});
}

void SvalHostedWidget::UpdateOpaqueRegion(
    const LayoutDeviceIntRegion& aRegion) {
  if (mOpaqueRegion != aRegion) {
    mOpaqueRegion = aRegion;
    SendOpaque();
  }
}

void SvalHostedWidget::SendOpaque() {
  if (!mShown || IsPopupWindow()) {
    return;
  }
  nsTArray<OpaqueRect> rects;
  for (auto iter = mOpaqueRegion.RectIter(); !iter.Done(); iter.Next()) {
    const LayoutDeviceIntRect& rect = iter.Get();
    rects.AppendElement(OpaqueRect{rect.x, rect.y, rect.width, rect.height});
  }
  const int fd =
      rects.IsEmpty()
          ? -1
          : SvalWindowHost::MakeFile(nsDependentCSubstring(
                reinterpret_cast<const char*>(rects.Elements()),
                rects.Length() * sizeof(OpaqueRect)));
  SvalWindowHost::Send({.type = MSG_OPAQUE, .view = mView}, fd);
  if (fd >= 0) {
    close(fd);
  }
}

nsresult SvalHostedWidget::SetTitle(const nsAString& aTitle) {
  CopyUTF16toUTF8(aTitle, mTitle);
  SendTitle();
  return NS_OK;
}

void SvalHostedWidget::SetWindowClass(const nsAString& aType,
                                      const nsAString& aClass,
                                      const nsAString& aName) {
  if (aClass.IsEmpty()) {
    mClass = gAppData->remotingName;
  } else {
    CopyUTF16toUTF8(aClass, mClass);
  }
  if (mShown && !IsPopupWindow()) {
    Msg msg = {.type = MSG_CLASS, .view = mView};
    SetText(msg, mClass);
    SvalWindowHost::Send(msg);
  }
}

void SvalHostedWidget::SendTitle() {
  if (!mShown || IsPopupWindow() || mTitle.IsEmpty()) {
    return;
  }
  Msg msg = {.type = MSG_TITLE, .view = mView};
  SetText(msg, mTitle);
  SvalWindowHost::Send(msg);
}

static const char* CursorName(nsCursor aCursor) {
  switch (aCursor) {
#define CURSOR(id, name) \
  case eCursor_##id:     \
    return name;
    CURSOR(wait, "wait")
    CURSOR(select, "text")
    CURSOR(hyperlink, "pointer")
    CURSOR(n_resize, "n-resize")
    CURSOR(s_resize, "s-resize")
    CURSOR(w_resize, "w-resize")
    CURSOR(e_resize, "e-resize")
    CURSOR(nw_resize, "nw-resize")
    CURSOR(se_resize, "se-resize")
    CURSOR(ne_resize, "ne-resize")
    CURSOR(sw_resize, "sw-resize")
    CURSOR(crosshair, "crosshair")
    CURSOR(move, "move")
    CURSOR(help, "help")
    CURSOR(copy, "copy")
    CURSOR(alias, "alias")
    CURSOR(context_menu, "context-menu")
    CURSOR(cell, "cell")
    CURSOR(grab, "grab")
    CURSOR(grabbing, "grabbing")
    CURSOR(spinning, "progress")
    CURSOR(zoom_in, "zoom-in")
    CURSOR(zoom_out, "zoom-out")
    CURSOR(not_allowed, "not-allowed")
    CURSOR(col_resize, "col-resize")
    CURSOR(row_resize, "row-resize")
    CURSOR(no_drop, "no-drop")
    CURSOR(vertical_text, "vertical-text")
    CURSOR(all_scroll, "all-scroll")
    CURSOR(nesw_resize, "nesw-resize")
    CURSOR(nwse_resize, "nwse-resize")
    CURSOR(ns_resize, "ns-resize")
    CURSOR(ew_resize, "ew-resize")
    CURSOR(none, "none")
#undef CURSOR
    default:
      return "default";
  }
}

void SvalHostedWidget::SetCursor(const Cursor& aCursor) {
  HeadlessWidget::SetCursor(aCursor);
  const char* name = CursorName(aCursor.mDefaultCursor);
  if (mCursor.Equals(name) && mPicture == aCursor) {
    return;
  }
  mCursor = name;
  mPicture = aCursor;
  SendCursor();
}

// A page's own cursor, as a message that carries it. None when it is too large
// to trust: it could pass for a part of the desktop.
static RefPtr<GdkPixbuf> CursorPicture(const nsIWidget::Cursor& aCursor,
                                       double aScale, Msg& aMsg) {
  if (!aCursor.IsCustom()) {
    return nullptr;
  }
  const nsIntSize size = nsIWidget::CustomCursorSize(aCursor);
  if (size.IsEmpty() || size.width > 128 || size.height > 128) {
    return nullptr;
  }
  // A page names the resolution, which may be any number at all.
  const double wanted = std::max(
      {aScale, double(aCursor.mResolution.mX), double(aCursor.mResolution.mY)});
  const int32_t scale =
      wanted >= 1.0 ? int32_t(std::ceil(std::min(wanted, 4.0))) : 1;
  RefPtr<GdkPixbuf> picture = nsImageToPixbuf::ImageToPixbuf(
      aCursor.mContainer, Some(nsIntSize(size.width * scale,
                                         size.height * scale)));
  if (picture && !gdk_pixbuf_get_has_alpha(picture)) {
    picture = dont_AddRef(gdk_pixbuf_add_alpha(picture, FALSE, 0, 0, 0));
  }
  if (picture) {
    aMsg.width = gdk_pixbuf_get_width(picture);
    aMsg.height = gdk_pixbuf_get_height(picture);
    aMsg.scale = scale;
    aMsg.x = aCursor.mHotspotX;
    aMsg.y = aCursor.mHotspotY;
  }
  return picture;
}

void SvalHostedWidget::SendCursor() {
  if (mShown && !mCursor.IsEmpty()) {
    Msg msg = {.type = MSG_CURSOR, .view = mView};
    SetText(msg, mCursor);
    int fd = -1;
    if (const RefPtr<GdkPixbuf> picture =
            CursorPicture(mPicture, Scale(), msg)) {
      nsCString bytes;
      const auto* pixels =
          reinterpret_cast<const char*>(gdk_pixbuf_get_pixels(picture));
      for (int32_t y = 0; y < msg.height; y++) {
        bytes.Append(pixels + ptrdiff_t(gdk_pixbuf_get_rowstride(picture)) * y,
                     size_t(msg.width) * 4);
      }
      fd = SvalWindowHost::MakeFile(bytes);
    }
    SvalWindowHost::Send(msg, fd);
    if (fd >= 0) {
      close(fd);
    }
  }
}

void SvalHostedWidget::Present(bool aBehind) {
  Msg msg = {.type = MSG_PRESENT, .view = mView, .down = aBehind};
  if (aBehind) {
    SvalWindowHost::Send(msg);
    return;
  }
  // A link from another application comes with its token, good for one window.
  nsGTKToolkit* toolkit = nsGTKToolkit::GetToolkit();
  const nsCString token = toolkit->GetActivationToken();
  if (token.Length() < sizeof(msg.text)) {
    memcpy(msg.text, token.get(), token.Length() + 1);
  }
  toolkit->SetActivationToken(""_ns);
  SvalWindowHost::Send(msg);
}

void SvalHostedWidget::SetFocus(Raise aRaise, dom::CallerType aCallerType) {
  // Raising a window is the desktop's to grant, and GTK asks for it.
  SvalHostedWidget* window = Window();
  if (aRaise == Raise::Yes && window->mShown) {
    window->Present();
  }
}

static GtkInputPurpose PurposeOf(const InputContext& aContext) {
  if (aContext.mIMEState.mEnabled == IMEEnabled::Password) {
    return GTK_INPUT_PURPOSE_PASSWORD;
  }
  for (const nsString* kind :
       {&aContext.mHTMLInputType, &aContext.mHTMLInputMode}) {
    if (kind->EqualsLiteral("email")) {
      return GTK_INPUT_PURPOSE_EMAIL;
    }
    if (kind->EqualsLiteral("url")) {
      return GTK_INPUT_PURPOSE_URL;
    }
    if (kind->EqualsLiteral("tel")) {
      return GTK_INPUT_PURPOSE_PHONE;
    }
    if (kind->EqualsLiteral("number") || kind->EqualsLiteral("decimal")) {
      return GTK_INPUT_PURPOSE_NUMBER;
    }
    if (kind->EqualsLiteral("numeric")) {
      return GTK_INPUT_PURPOSE_DIGITS;
    }
  }
  return GTK_INPUT_PURPOSE_FREE_FORM;
}

static uint32_t HintsOf(const InputContext& aContext) {
  // GTK 4's GTK_INPUT_HINT_PRIVATE, which GTK 3's headers lack.
  static constexpr uint32_t kPrivate = 1 << 11;
  uint32_t hints = GTK_INPUT_HINT_NONE;
  if (aContext.mInPrivateBrowsing ||
      aContext.mIMEState.mEnabled == IMEEnabled::Password) {
    hints |= kPrivate;
  }
  if (aContext.mHTMLInputMode.EqualsLiteral("none")) {
    hints |= GTK_INPUT_HINT_INHIBIT_OSK;
  }
  if (aContext.mAutocapitalize.EqualsLiteral("characters")) {
    hints |= GTK_INPUT_HINT_UPPERCASE_CHARS;
  } else if (aContext.mAutocapitalize.EqualsLiteral("sentences")) {
    hints |= GTK_INPUT_HINT_UPPERCASE_SENTENCES;
  } else if (aContext.mAutocapitalize.EqualsLiteral("words")) {
    hints |= GTK_INPUT_HINT_UPPERCASE_WORDS;
  }
  return hints;
}

void SvalHostedWidget::SetInputContext(const InputContext& aContext,
                                       const InputContextAction& aAction) {
  HeadlessWidget::SetInputContext(aContext, aAction);
  SvalWindowHost::Send({.type = MSG_INPUT_AREA,
                        .view = Window()->mView,
                        .code = uint32_t(PurposeOf(aContext)),
                        .state = HintsOf(aContext),
                        .count = aAction.mCause == InputContextAction::CAUSE_MOUSE ||
                                 aAction.mCause == InputContextAction::CAUSE_TOUCH,
                        .down = aContext.mIMEState.IsEditable()});
}

void SvalHostedWidget::SendInputPlace() {
  if (mGone || !mInputContext.mIMEState.IsEditable()) {
    return;
  }
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  WidgetQueryContentEvent caret(true, eQueryCaretRect, this);
  WidgetQueryContentEvent::Options options;
  options.mRelativeToInsertionPoint = true;
  caret.InitForQueryCaretRect(int64_t(mComposedAt), options);
  DispatchEvent(&caret);
  if (caret.Failed() || mGone) {
    return;
  }
  const double scale = Scale();
  const LayoutDeviceIntRect& rect = caret.mReply->mRect;
  SvalWindowHost::Send({.type = MSG_INPUT_PLACE,
                        .view = Window()->mView,
                        .height = int32_t(std::lround(rect.height / scale)),
                        .x = rect.x / scale,
                        .y = rect.y / scale});
}

bool SvalHostedWidget::GetEditCommands(NativeKeyBindingsType aType,
                                       const WidgetKeyboardEvent& aEvent,
                                       nsTArray<CommandInt>& aCommands) {
  if (NS_WARN_IF(!nsIWidget::GetEditCommands(aType, aEvent, aCommands))) {
    return false;
  }
  Maybe<WritingMode> writingMode;
  if (aEvent.NeedsToRemapNavigationKey()) {
    if (RefPtr<TextEventDispatcher> dispatcher = GetTextEventDispatcher()) {
      writingMode = dispatcher->MaybeQueryWritingModeAtSelection();
    }
  }
  // GTK's own keys, from a table. What asks GTK for them needs a display,
  // which this process has none of.
  NativeKeyBindings::GetEditCommandsForTests(aType, aEvent, writingMode,
                                             aCommands);
  return true;
}

// ---- What the window reports

void SvalHostedWidget::OnHostMessage(const Msg& aMsg) {
  if (mGone) {
    return;
  }
  switch (aMsg.type) {
    case MSG_SIZE:
      OnSize(aMsg);
      break;
    case MSG_STATE:
      OnState(aMsg.state);
      break;
    case MSG_SCREEN:
      OnScreen(aMsg);
      break;
    case MSG_MOVED_BY:
      if (mLockedAt) {
        OnLockedMove(aMsg, aMsg.dx, aMsg.dy);
      }
      break;
    case MSG_MOTION:
    case MSG_LEAVE:
    case MSG_BUTTON:
      OnMouse(aMsg);
      break;
    case MSG_SCROLL:
      OnScroll(aMsg);
      break;
    case MSG_PAN:
      OnPan(aMsg);
      break;
    case MSG_PINCH:
      OnPinch(aMsg);
      break;
    case MSG_TOUCH:
      OnTouch(aMsg);
      break;
    case MSG_KEY:
      OnKey(aMsg);
      break;
    case MSG_DRAG_MOTION:
    case MSG_DRAG_LEAVE:
    case MSG_DRAG_DROP:
      if (RefPtr<SvalDragService> service = SvalDragService::Get()) {
        RefPtr<SvalHostedWidget> widget(this);
        service->OnMessage(widget, aMsg);
      }
      break;
    case MSG_DISMISS:
      RollUpAll();
      break;
    case MSG_CLOSE:
      if (mWidgetListener) {
        mWidgetListener->RequestWindowClose(this);
      }
      break;
    default:
      break;
  }
}

void SvalHostedWidget::OnSize(const Msg& aMsg) {
  const LayoutDeviceIntSize size(aMsg.width, aMsg.height);
  const bool scaleChanged = aMsg.scale != mScale;
  mScale = aMsg.scale;
  if (scaleChanged) {
    NotifyAPZOfDPIChange();
  }
  if (size != mBounds.Size()) {
    SvalWindowHost::BeginResize();
  }
  mBounds.SizeTo(size);
  if (mCompositorWidget) {
    mCompositorWidget->NotifyClientSizeChanged(size);
  }
  if (scaleChanged) {
    if (PresShell* presShell = GetPresShell()) {
      presShell->BackingScaleFactorChanged();
    }
  }
  if (mWidgetListener) {
    mWidgetListener->WindowResized(this, size);
  }
  if (mAttachedWidgetListener) {
    mAttachedWidgetListener->WindowResized(this, size);
  }
  // The window holds its own frame until the page at this size arrives, so
  // the page is drawn at once and does not wait for the next refresh.
  if (RefPtr<PresShell> presShell = GetPresShell()) {
    presShell->PaintSynchronously();
  }
}

// Wayland keeps a window's place on its screen to itself, so every window is
// at its screen's corner, and only the size of the screen means anything.
void SvalHostedWidget::OnScreen(const Msg& aMsg) {
  const LayoutDeviceIntRect rect(
      0, 0, int32_t(std::lround(aMsg.width * aMsg.scale)),
      int32_t(std::lround(aMsg.height * aMsg.scale)));
  const float scale = float(aMsg.scale);
  mScreen = MakeRefPtr<Screen>(
      rect, rect, 24, 24, uint32_t(std::max(0, aMsg.count)),
      DesktopToLayoutDeviceScale(scale), CSSToLayoutDeviceScale(scale),
      96.0f * scale, Screen::IsPseudoDisplay::No, Screen::IsHDR::No, 80.0f,
      1000.0f);
  SvalWindowHost::RefreshScreens();
}

already_AddRefed<Screen> SvalHostedWidget::GetWidgetScreen() {
  if (const RefPtr<Screen>& screen = Window()->mScreen) {
    return do_AddRef(screen);
  }
  return HeadlessWidget::GetWidgetScreen();
}

void* SvalHostedWidget::GetNativeData(uint32_t aDataType) {
  if (aDataType == NS_RAW_NATIVE_IME_CONTEXT) {
    // Gecko tells the steps of one composition by this. A window has one input
    // method, which its popups share.
    void* pseudo = GetPseudoIMEContext();
    return pseudo ? pseudo : Window();
  }
  return HeadlessWidget::GetNativeData(aDataType);
}

uint32_t SvalHostedWidget::GetMaxTouchPoints() const {
  return SvalWindowHost::HasTouchscreen() ? 5 : 0;
}

void SvalHostedWidget::SetIsDragSource(bool aIsSource) {
  if (IsPopupWindow()) {
    if (nsMenuPopupFrame* frame = GetPopupFrame()) {
      frame->SetIsDragSource(aIsSource);
    }
  }
}

void SvalHostedWidget::StartAccessibility() {
#ifdef ACCESSIBILITY
  if (mActive && a11y::ShouldA11yBeEnabled()) {
    (void)GetRootAccessible();
  }
#endif
}

void SvalHostedWidget::OnState(uint32_t aState) {
  const nsSizeMode mode = aState & STATE_FULLSCREEN  ? nsSizeMode_Fullscreen
                          : aState & STATE_MAXIMIZED ? nsSizeMode_Maximized
                                                     : nsSizeMode_Normal;
  const bool tiled = aState & STATE_TILED;
  // The desktop also changes it by itself, which is the last word then.
  if (mode != mSizeMode ||
      (mAskedMode == nsSizeMode_Minimized && (aState & STATE_ACTIVE))) {
    mAskedMode = mode;
  }
  const bool hidden = aState & STATE_HIDDEN;
  if (hidden != mIsFullyOccluded) {
    mIsFullyOccluded = hidden;
    if (mWidgetListener) {
      mWidgetListener->OcclusionStateChanged(hidden);
    }
  }
  if (mode != mSizeMode || tiled != mIsTiled) {
    mSizeMode = mode;
    mEffectiveSizeMode = mode;
    mIsTiled = tiled;
    if (mWidgetListener) {
      mWidgetListener->SizeModeChanged(mode);
    }
  }
  const bool active = aState & STATE_ACTIVE;
  if (active != mActive) {
    mActive = active;
    // A drag takes the focus, and one of something in a menu ends with the
    // menu.
    if (!SvalDragService::DragsFromSval()) {
      if (!active) {
        // An extension's popup stays open unless its window goes too.
        RollUpAll(/* aFocusOnly */ !hidden &&
                  mAskedMode != nsSizeMode_Minimized);
      } else if (!OpenPopupIsOver(this)) {
        RollUpAll();
      }
    }
    // Before the focus it reports on moves.
    StartAccessibility();
    if (mWidgetListener) {
      if (active) {
        mWidgetListener->WindowActivated();
      } else {
        mWidgetListener->WindowDeactivated();
      }
    }
  }
}

Modifiers SvalHostedWidget::ToModifiers(uint32_t aState) {
  Modifiers modifiers = 0;
  const std::pair<uint32_t, Modifiers> kPairs[] = {
      {MOD_SHIFT, MODIFIER_SHIFT},         {MOD_CONTROL, MODIFIER_CONTROL},
      {MOD_ALT, MODIFIER_ALT},             {MOD_SUPER, MODIFIER_META},
      {MOD_CAPS_LOCK, MODIFIER_CAPSLOCK},  {MOD_NUM_LOCK, MODIFIER_NUMLOCK},
      {MOD_ALT_GRAPH, MODIFIER_ALTGRAPH},
      {MOD_SCROLL_LOCK, MODIFIER_SCROLLLOCK},
  };
  for (const auto& [bit, modifier] : kPairs) {
    if (aState & bit) {
      modifiers |= modifier;
    }
  }
  return modifiers;
}

// When it happened, which a busy moment may put well before now. Wayland's
// desktops count from the same clock as this process (nsWindow's
// GetEventTimeStamp).
static TimeStamp TimeOf(const Msg& aMsg) {
  const TimeStamp now = TimeStamp::Now();
  if (!aMsg.time) {
    return now;
  }
  const int64_t clock = g_get_monotonic_time() / 1000;
  const int64_t time = clock - int32_t(uint32_t(clock) - aMsg.time);
  const TimeStamp then = TimeStamp::FromSystemTime(
      BaseTimeDurationPlatformUtils::TicksFromMilliseconds(double(time)));
  return then < now ? then : now;
}

static int16_t ToButtons(uint32_t aState) {
  return (aState & MOD_BUTTON1 ? MouseButtonsFlag::ePrimaryFlag : 0) |
         (aState & MOD_BUTTON2 ? MouseButtonsFlag::eMiddleFlag : 0) |
         (aState & MOD_BUTTON3 ? MouseButtonsFlag::eSecondaryFlag : 0);
}

LayoutDeviceIntPoint SvalHostedWidget::ToDevice(double aX, double aY) const {
  const double scale = Scale();
  return LayoutDeviceIntPoint::Floor(float(aX * scale), float(aY * scale));
}

void SvalHostedWidget::DispatchDragEvent(EventMessage aMessage,
                                         const LayoutDeviceIntPoint& aPoint,
                                         Modifiers aModifiers) {
  if (mGone) {
    return;
  }
  WidgetDragEvent event(true, aMessage, this);
  event.mRefPoint = aPoint;
  event.mModifiers = aModifiers;
  event.AssignEventTime(WidgetEventTime());
  DispatchInputEvent(&event);
}

void SvalHostedWidget::TitlebarClick(bool aDouble) {
  switch (SvalWindowHost::TitlebarClick(aDouble)) {
    case CLICK_MAXIMIZE:
      SetSizeMode(mSizeMode == nsSizeMode_Maximized ? nsSizeMode_Normal
                                                    : nsSizeMode_Maximized);
      break;
    case CLICK_MINIMIZE:
      SetSizeMode(nsSizeMode_Minimized);
      break;
    case CLICK_MENU:
      SvalWindowHost::Send({.type = MSG_WINDOW_MENU, .view = mView});
      break;
    default:
      break;
  }
}

void SvalHostedWidget::LockNativePointer(NativePointerLockMode aMode) {
  mLockedAt = Some(ToDevice(mPointerX, mPointerY));
  mLockedRestX = mLockedRestY = 0;
  SvalWindowHost::Send({.type = MSG_LOCK_POINTER,
                        .view = mView,
                        .count = aMode == NativePointerLockMode::Unadjusted,
                        .down = 1});
}

void SvalHostedWidget::UnlockNativePointer() {
  if (mLockedAt) {
    mLockedAt = Nothing();
    SvalWindowHost::Send({.type = MSG_LOCK_POINTER, .view = mView});
  }
}

// Gecko puts a held pointer in the middle of the window by this, which is no
// movement of the mouse.
nsresult SvalHostedWidget::SynthesizeNativeMouseMove(
    LayoutDeviceIntPoint aPoint, nsISynthesizedEventCallback* aCallback) {
  if (!mLockedAt) {
    return HeadlessWidget::SynthesizeNativeMouseMove(aPoint, aCallback);
  }
  AutoSynthesizedEventCallbackNotifier notifier(aCallback);
  mLockedAt = Some(aPoint - WidgetToScreenOffset());
  WidgetMouseEvent event(true, eMouseMove, this, WidgetMouseEvent::eReal);
  event.mRefPoint = *mLockedAt;
  event.mMovement = Some(LayoutDeviceIntPoint(0, 0));
  event.AssignEventTime(WidgetEventTime());
  DispatchInputEvent(&event);
  return NS_OK;
}

nsresult SvalHostedWidget::SynthesizeNativeMouseEvent(
    LayoutDeviceIntPoint aPoint, NativeMouseMessage aNativeMessage,
    MouseButton aButton, NativeModifiers aModifierFlags,
    nsISynthesizedEventCallback* aCallback) {
  AutoSynthesizedEventCallbackNotifier notifier(aCallback);
  RefPtr<SvalHostedWidget> target = SvalWindowHost::PopupAt(Window(), aPoint);
  if (!target) {
    target = Window();
  }
  const LayoutDeviceIntPoint point = aPoint - target->WidgetToScreenOffset();
  // The middle of the pixel, which no scale rounds to the one before.
  Msg msg = {.x = (point.x + 0.5) / Scale(), .y = (point.y + 0.5) / Scale()};
  const bool press = aNativeMessage == NativeMouseMessage::ButtonDown;
  msg.state = mTestButtons;
  if (aNativeMessage == NativeMouseMessage::Move) {
    msg.type = MSG_MOTION;
  } else if (press || aNativeMessage == NativeMouseMessage::ButtonUp) {
    msg.type = MSG_BUTTON;
    msg.code = aButton == MouseButton::ePrimary  ? 1
               : aButton == MouseButton::eMiddle ? 2
                                                 : 3;
    const uint32_t bit = aButton == MouseButton::ePrimary  ? MOD_BUTTON1
                         : aButton == MouseButton::eMiddle ? MOD_BUTTON2
                                                           : MOD_BUTTON3;
    mTestButtons = press ? mTestButtons | bit : mTestButtons & ~bit;
    msg.count = 1;
    msg.down = press;
  } else {
    return NS_ERROR_UNEXPECTED;
  }
  target->OnMouse(msg);
  return NS_OK;
}

void SvalHostedWidget::OnLockedMove(const Msg& aMsg, double aX, double aY) {
  const double scale = Scale();
  const double x = aX * scale + mLockedRestX, y = aY * scale + mLockedRestY;
  const LayoutDeviceIntPoint moved{int32_t(x), int32_t(y)};
  mLockedRestX = x - moved.x;
  mLockedRestY = y - moved.y;
  if (moved == LayoutDeviceIntPoint()) {
    return;
  }
  WidgetMouseEvent event(true, eMouseMove, this, WidgetMouseEvent::eReal);
  event.mRefPoint = *mLockedAt;
  event.mMovement = Some(moved);
  event.mModifiers = ToModifiers(aMsg.state);
  event.mButtons = ToButtons(aMsg.state);
  event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
  DispatchInputEvent(&event);
}

void SvalHostedWidget::OnMouse(const Msg& aMsg) {
  const double dx = aMsg.x - mPointerX, dy = aMsg.y - mPointerY;
  mPointerX = aMsg.x;
  mPointerY = aMsg.y;
  // The pointer moves until the desktop holds it, and all along on one that
  // can't.
  if (aMsg.type == MSG_MOTION && mLockedAt) {
    OnLockedMove(aMsg, dx, dy);
    return;
  }
  const double scale = Scale();
  const auto point = LayoutDeviceIntPoint::Floor(float(aMsg.x * scale),
                                                 float(aMsg.y * scale));
  const bool press = aMsg.type == MSG_BUTTON && aMsg.down;
  if (press && RollUp(point, /* aWheel */ false)) {
    return;
  }

  if (aMsg.type == MSG_BUTTON && aMsg.code >= 8) {
    const bool back = aMsg.code == 8;
    if (press && aMsg.code <= 10 &&
        Preferences::GetBool(
            back ? "mousebutton.4th.enabled" : "mousebutton.5th.enabled",
            true)) {
      RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
      WidgetCommandEvent event(
          true, back ? nsGkAtoms::Back : nsGkAtoms::Forward, this);
      DispatchEvent(&event);
    }
    return;
  }

  const EventMessage message = aMsg.type == MSG_LEAVE    ? eMouseExitFromWidget
                               : aMsg.type == MSG_MOTION ? eMouseMove
                               : aMsg.down               ? eMouseDown
                                                         : eMouseUp;
  WidgetMouseEvent event(true, message, this);
  event.mRefPoint = point;
  event.mModifiers = ToModifiers(aMsg.state);
  event.mButtons = ToButtons(aMsg.state);
  event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
  if (aMsg.type == MSG_LEAVE) {
    event.mExitFrom = Some(IsPopupWindow()
                               ? WidgetMouseEvent::ePlatformChild
                               : WidgetMouseEvent::ePlatformTopLevel);
  }
  if (aMsg.type == MSG_BUTTON) {
    int16_t flag = 0;
    switch (aMsg.code) {
      case 1:
        event.mButton = MouseButton::ePrimary;
        flag = MouseButtonsFlag::ePrimaryFlag;
        break;
      case 2:
        event.mButton = MouseButton::eMiddle;
        flag = MouseButtonsFlag::eMiddleFlag;
        break;
      case 3:
        event.mButton = MouseButton::eSecondary;
        flag = MouseButtonsFlag::eSecondaryFlag;
        break;
      default:
        return;
    }
    // The state is the one before the event.
    event.mButtons = aMsg.down ? event.mButtons | flag : event.mButtons & ~flag;
    event.mClickCount = std::max(1, aMsg.count);
  }
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  const ContentAndAPZEventStatus status = DispatchInputEvent(&event);
  if (mGone || !press) {
    return;
  }
  if (aMsg.code == 1 && !IsPopupWindow() &&
      mDraggingRegion.Contains(point.x, point.y) &&
      status.mContentStatus != nsEventStatus_eConsumeNoDefault) {
    if (aMsg.count == 2) {
      TitlebarClick(/* aDouble */ true);
    } else {
      SvalWindowHost::Send({.type = MSG_MOVE, .view = mView});
    }
  }
  if (aMsg.code == 2 && !IsPopupWindow() &&
      mDraggingRegion.Contains(point.x, point.y) &&
      status.mContentStatus != nsEventStatus_eConsumeNoDefault) {
    TitlebarClick(/* aDouble */ false);
  }
  if (aMsg.code == 3) {
    WidgetPointerEvent menu(true, eContextMenu, this,
                            WidgetMouseEvent::eNormal);
    menu.mRefPoint = point;
    menu.mModifiers = event.mModifiers;
    menu.mButton = MouseButton::eSecondary;
    menu.mClickCount = 1;
    menu.AssignEventTime(event);
    DispatchInputEvent(&menu);
  }
}

void SvalHostedWidget::OnScroll(const Msg& aMsg) {
  const LayoutDeviceIntPoint point = ToDevice(aMsg.x, aMsg.y);
  if (RollUp(point, /* aWheel */ true)) {
    return;
  }
  WidgetWheelEvent event(true, eWheel, this);
  event.mRefPoint = point;
  event.mModifiers = ToModifiers(aMsg.state);
  if (aMsg.count) {
    event.mDeltaMode = dom::WheelEvent_Binding::DOM_DELTA_PIXEL;
    event.mDeltaX = aMsg.dx * Scale();
    event.mDeltaY = aMsg.dy * Scale();
  } else {
    event.mDeltaMode = dom::WheelEvent_Binding::DOM_DELTA_LINE;
    event.mDeltaX = aMsg.dx * 3;
    event.mDeltaY = aMsg.dy * 3;
    event.mWheelTicksX = aMsg.dx;
    event.mWheelTicksY = aMsg.dy;
  }
  event.mIsNoLineOrPageDelta = true;
  event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
  DispatchInputEvent(&event);
}

static ScreenPoint ToScreen(const LayoutDeviceIntPoint& aPoint) {
  return ViewAs<ScreenPixel>(
      LayoutDevicePoint(aPoint),
      PixelCastJustification::LayoutDeviceIsScreenForUntransformedEvent);
}

// A touchpad's scroll, which glides on when the fingers lift, and goes back
// or forward when it is sideways and the page has no more to show.
void SvalHostedWidget::OnPan(const Msg& aMsg) {
  // A DOM wheel event marks no lift, and the Workspace panel's swipe goes on
  // as the fingers let go (`SvalPanelSwitcher`).
  if (aMsg.code == GESTURE_END || aMsg.code == GESTURE_CANCEL) {
    if (nsCOMPtr<nsIObserverService> observers =
            services::GetObserverService()) {
      observers->NotifyObservers(nullptr, "sval-touchpad-lift", nullptr);
    }
  }
  const LayoutDeviceIntPoint point = ToDevice(aMsg.x, aMsg.y);
  if (aMsg.code == GESTURE_BEGIN && RollUp(point, /* aWheel */ true)) {
    return;
  }
  const PanGestureInput::PanGestureType type =
      aMsg.code == GESTURE_REST    ? PanGestureInput::PANGESTURE_MAYSTART
      : aMsg.code == GESTURE_BEGIN ? PanGestureInput::PANGESTURE_START
      : aMsg.code == GESTURE_MOVE  ? PanGestureInput::PANGESTURE_PAN
      : aMsg.code == GESTURE_END   ? PanGestureInput::PANGESTURE_END
                                   : PanGestureInput::PANGESTURE_CANCELLED;
  // Gecko's multiplier is for the tenths of a pixel GTK 3 counted in.
  const double multiplier =
      StaticPrefs::apz_gtk_pangesture_pixel_delta_mode_multiplier() / 10 *
      Scale();
  PanGestureInput pan(
      type, TimeOf(aMsg), ToScreen(point),
      ScreenPoint(float(aMsg.dx * multiplier), float(aMsg.dy * multiplier)),
      ToModifiers(aMsg.state));
  pan.mDeltaType = PanGestureInput::PANDELTA_PIXEL;
  pan.mSimulateMomentum = StaticPrefs::apz_gtk_kinetic_scroll_enabled();

  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  if (mSwipeTracker &&
      mSwipeTracker->ProcessEvent(pan) == nsEventStatus_eConsumeNoDefault) {
    return;
  }
  layers::APZEventResult result;
  if (mAPZC) {
    result = mAPZC->InputBridge()->ReceiveInputEvent(pan);
    if (result.GetStatus() == nsEventStatus_eConsumeNoDefault) {
      return;
    }
  }
  WidgetWheelEvent event = pan.ToWidgetEvent(this);
  if (mAPZC) {
    event = MayStartSwipeForAPZ(pan, result);
  } else if (MayStartSwipeForNonAPZ(pan)) {
    return;
  }
  ProcessUntransformedAPZEvent(&event, result);
}

void SvalHostedWidget::OnPinch(const Msg& aMsg) {
  const bool ends = aMsg.code == GESTURE_END || aMsg.code == GESTURE_CANCEL;
  float span = float(aMsg.scale);
  float before = mPinchSpan;
  if (aMsg.code == GESTURE_BEGIN) {
    mPinchFocus = ToScreen(ToDevice(aMsg.x, aMsg.y));
    // A pinch begins at 1, and a wheel event made of no change is dropped.
    before = 0.999f;
  } else if (ends) {
    span = before = 1.0f;
  } else {
    mPinchFocus += ScreenPoint(float(aMsg.dx * Scale()),
                               float(aMsg.dy * Scale()));
    if (span == before) {
      return;
    }
  }
  mPinchSpan = span;
  PinchGestureInput pinch(aMsg.code == GESTURE_BEGIN
                              ? PinchGestureInput::PINCHGESTURE_START
                          : ends ? PinchGestureInput::PINCHGESTURE_END
                                 : PinchGestureInput::PINCHGESTURE_SCALE,
                          PinchGestureInput::TRACKPAD, TimeOf(aMsg),
                          ExternalPoint(0, 0), mPinchFocus, 100.0f * span,
                          100.0f * before, ToModifiers(aMsg.state));
  DispatchPinchGestureInput(pinch);
}

void SvalHostedWidget::OnTouch(const Msg& aMsg) {
  const LayoutDeviceIntPoint point = ToDevice(aMsg.x, aMsg.y);
  const bool begins = aMsg.code == GESTURE_BEGIN;
  if (begins && mTouches.empty() && RollUp(point, /* aWheel */ false)) {
    return;
  }
  if (!begins && !mTouches.count(aMsg.count)) {
    return;
  }
  const EventMessage message = begins                      ? eTouchStart
                               : aMsg.code == GESTURE_MOVE ? eTouchMove
                               : aMsg.code == GESTURE_END  ? eTouchEnd
                                                           : eTouchCancel;
  auto touch = MakeRefPtr<dom::Touch>(aMsg.count, point,
                                      LayoutDeviceIntPoint(1, 1), 0.0f, 0.0f);
  WidgetTouchEvent event(true, message, this);
  event.mModifiers = ToModifiers(aMsg.state);
  event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
  if (begins || message == eTouchMove) {
    mTouches[aMsg.count] = touch;
    for (const auto& [id, each] : mTouches) {
      event.mTouches.AppendElement(MakeRefPtr<dom::Touch>(*each));
    }
  } else {
    // The end of a finger names it alone.
    mTouches.erase(aMsg.count);
    event.mTouches.AppendElement(touch);
  }
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  const ContentAndAPZEventStatus status = DispatchInputEvent(&event);
  if (begins && !mGone && !IsPopupWindow() && mTouches.size() == 1 &&
      mDraggingRegion.Contains(point.x, point.y) &&
      status.mApzStatus != nsEventStatus_eConsumeNoDefault) {
    SvalWindowHost::Send({.type = MSG_MOVE, .view = mView});
  }
}

// ---- Keys, whose layout GTK has already applied

static KeyNameIndex ToKeyName(uint32_t aKeyval) {
  switch (aKeyval) {
#define NS_NATIVE_KEY_TO_DOM_KEY_NAME_INDEX(aNativeKey, aKeyNameIndex) \
  case aNativeKey:                                                     \
    return aKeyNameIndex;
#include "NativeKeyToDOMKeyName.inc"
#undef NS_NATIVE_KEY_TO_DOM_KEY_NAME_INDEX
    default:
      return KEY_NAME_INDEX_Unidentified;
  }
}

static CodeNameIndex ToCodeName(uint32_t aHardwareCode) {
  switch (aHardwareCode) {
#define NS_NATIVE_KEY_TO_DOM_CODE_NAME_INDEX(aNativeKey, aCodeNameIndex) \
  case aNativeKey:                                                       \
    return aCodeNameIndex;
#include "NativeKeyToDOMCodeName.inc"
#undef NS_NATIVE_KEY_TO_DOM_CODE_NAME_INDEX
    default:
      return CODE_NAME_INDEX_UNKNOWN;
  }
}

static uint32_t ToLocation(uint32_t aKeyval) {
  switch (aKeyval) {
    case GDK_KEY_Shift_L:
    case GDK_KEY_Control_L:
    case GDK_KEY_Alt_L:
    case GDK_KEY_Super_L:
    case GDK_KEY_Hyper_L:
    case GDK_KEY_Meta_L:
      return eKeyLocationLeft;
    case GDK_KEY_Shift_R:
    case GDK_KEY_Control_R:
    case GDK_KEY_Alt_R:
    case GDK_KEY_Super_R:
    case GDK_KEY_Hyper_R:
    case GDK_KEY_Meta_R:
      return eKeyLocationRight;
    default:
      return aKeyval >= GDK_KEY_KP_Space && aKeyval <= GDK_KEY_KP_Equal
                 ? eKeyLocationNumpad
                 : eKeyLocationStandard;
  }
}

// The code Firefox gives a key that types something, from the characters it
// types alone, with Shift, and in the layout that has Latin letters
// (KeymapWrapper::ComputeDOMKeyCode).
static uint32_t ToKeyCode(const Msg& aMsg, CodeNameIndex aCode) {
  if (aMsg.code >= GDK_KEY_KP_0 && aMsg.code <= GDK_KEY_KP_9) {
    return NS_VK_NUMPAD0 + (aMsg.code - GDK_KEY_KP_0);
  }
  switch (aMsg.code) {
    case GDK_KEY_KP_Multiply:
      return NS_VK_MULTIPLY;
    case GDK_KEY_KP_Add:
      return NS_VK_ADD;
    case GDK_KEY_KP_Separator:
      return NS_VK_SEPARATOR;
    case GDK_KEY_KP_Subtract:
      return NS_VK_SUBTRACT;
    case GDK_KEY_KP_Decimal:
      return NS_VK_DECIMAL;
    case GDK_KEY_KP_Divide:
      return NS_VK_DIVIDE;
    default:
      break;
  }
  const KeyInfo& key = aMsg.key;
  const bool latin = key.flags & KEY_HAS_LATIN;
  const uint32_t characters[] = {key.plain, key.shifted, latin ? key.latin : 0,
                                 latin ? key.latin_shifted : 0};
  for (const uint32_t c : characters) {
    if (IsLetterOrDigit(c)) {
      return WidgetUtils::ComputeKeyCodeFromChar(c);
    }
  }
  for (const uint32_t c : characters) {
    if (c >= 0x20 && c < 0x7F) {
      return WidgetUtils::ComputeKeyCodeFromChar(c);
    }
  }
  return WidgetKeyboardEvent::GetFallbackKeyCodeOfPunctuationKey(aCode);
}

bool SvalHostedWidget::OnCommandKey(const Msg& aMsg, KeyNameIndex aName) {
  nsAtom* command = nullptr;
  EventMessage edit = eVoidEvent;
  switch (aMsg.code) {
    case GDK_KEY_Back:
      command = nsGkAtoms::Back;
      break;
    case GDK_KEY_Forward:
      command = nsGkAtoms::Forward;
      break;
    case GDK_KEY_Reload:
    case GDK_KEY_Refresh:
      command = nsGkAtoms::Reload;
      break;
    case GDK_KEY_Stop:
      command = nsGkAtoms::Stop;
      break;
    case GDK_KEY_Search:
      command = nsGkAtoms::Search;
      break;
    case GDK_KEY_Favorites:
      command = nsGkAtoms::Bookmarks;
      break;
    case GDK_KEY_HomePage:
      command = nsGkAtoms::Home;
      break;
    // F14, F16, F18 and F20 are old names for Undo, Copy, Paste and Cut.
    case GDK_KEY_Copy:
    case GDK_KEY_F16:
      edit = eContentCommandCopy;
      break;
    case GDK_KEY_Cut:
    case GDK_KEY_F20:
      edit = eContentCommandCut;
      break;
    case GDK_KEY_Paste:
    case GDK_KEY_F18:
      edit = eContentCommandPaste;
      break;
    case GDK_KEY_Redo:
      edit = eContentCommandRedo;
      break;
    case GDK_KEY_Undo:
    case GDK_KEY_F14:
      edit = eContentCommandUndo;
      break;
    default:
      break;
  }
  if (command) {
    WidgetCommandEvent event(true, command, this);
    DispatchEvent(&event);
    return true;
  }
  if (edit != eVoidEvent) {
    WidgetContentCommandEvent event(true, edit, this);
    DispatchEvent(&event);
    return true;
  }

  if (aName != KEY_NAME_INDEX_ContextMenu && aName != KEY_NAME_INDEX_F10) {
    return false;
  }
  WidgetPointerEvent menu(true, eContextMenu, this,
                          WidgetMouseEvent::eContextMenuKey);
  menu.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
  menu.mClickCount = 1;
  menu.mModifiers = ToModifiers(aMsg.state);
  if (menu.IsControl() || menu.IsMeta() || menu.IsAlt() ||
      (aName == KEY_NAME_INDEX_F10 && !menu.IsShift())) {
    return false;
  }
  if (aName == KEY_NAME_INDEX_F10) {
    // With Shift, a page could not answer the event.
    menu.mModifiers &= ~MODIFIER_SHIFT;
  }
  DispatchInputEvent(&menu);
  return true;
}

void SvalHostedWidget::OnKey(const Msg& aMsg) {
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  RefPtr<TextEventDispatcher> dispatcher = GetTextEventDispatcher();
  if (NS_FAILED(dispatcher->BeginNativeInputTransaction())) {
    return;
  }
  const bool taken = aMsg.key.flags & KEY_TAKEN;
  const EventMessage message = aMsg.down ? eKeyDown : eKeyUp;
  WidgetKeyboardEvent event(true, message, this);
  event.mModifiers = ToModifiers(aMsg.state);
  event.mIsRepeat = aMsg.key.flags & KEY_REPEATS;
  event.mCodeNameIndex = ToCodeName(uint32_t(aMsg.count));
  event.mLocation = ToLocation(aMsg.code);
  event.mKeyNameIndex = ToKeyName(aMsg.code);
  if (taken && !(aMsg.key.flags & KEY_COMPOSES)) {
    event.mKeyNameIndex = KEY_NAME_INDEX_Process;
    event.mKeyCode = NS_VK_PROCESSKEY;
  } else if (event.mKeyNameIndex == KEY_NAME_INDEX_Unidentified &&
             aMsg.text[0]) {
    event.mKeyNameIndex = KEY_NAME_INDEX_USE_STRING;
    event.mKeyValue = NS_ConvertUTF8toUTF16(aMsg.text);
    event.mKeyCode = ToKeyCode(aMsg, event.mCodeNameIndex);
  } else {
    event.mKeyCode =
        WidgetKeyboardEvent::ComputeKeyCodeFromKeyNameIndex(event.mKeyNameIndex);
    if (!event.mKeyCode && IsLetterOrDigit(aMsg.key.plain)) {
      event.mKeyCode = WidgetUtils::ComputeKeyCodeFromChar(aMsg.key.plain);
    }
  }
  event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));

  // Only a key that types its own character has others to find a shortcut by.
  char own[8] = {};
  if (aMsg.key.own) {
    own[g_unichar_to_utf8(aMsg.key.own, own)] = 0;
  }
  void* data = !taken && aMsg.key.own && !strcmp(own, aMsg.text)
                   ? const_cast<Msg*>(&aMsg)
                   : nullptr;
  nsEventStatus status = nsEventStatus_eIgnore;
  dispatcher->DispatchKeyboardEvent(message, event, status, data);
  if (!aMsg.down || taken || mGone ||
      status == nsEventStatus_eConsumeNoDefault ||
      OnCommandKey(aMsg, event.mKeyNameIndex)) {
    return;
  }
  dispatcher->MaybeDispatchKeypressEvents(event, status, data);
}

static TextRangeStyle::LineStyle ToLineStyle(uint32_t aUnderline) {
  switch (aUnderline) {
    case PANGO_UNDERLINE_NONE:
      return TextRangeStyle::LineStyle::None;
    case PANGO_UNDERLINE_DOUBLE:
      return TextRangeStyle::LineStyle::Double;
    case PANGO_UNDERLINE_ERROR:
      return TextRangeStyle::LineStyle::Wavy;
    default:
      return TextRangeStyle::LineStyle::Solid;
  }
}

static nscolor ToColor(uint32_t aColor) {
  return NS_RGB(uint8_t(aColor >> 16), uint8_t(aColor >> 8), uint8_t(aColor));
}

// The clauses as Gecko takes them, which cover the whole text
// (IMContextWrapper::CreateTextRangeArray). The one the caret is in is the
// one the user works on, whose start is returned.
static uint32_t ToRanges(Span<const PreeditClause> aClauses,
                         const nsCString& aText, uint32_t aLength,
                         uint32_t aCaret, TextRangeArray& aRanges) {
  const auto toUtf16 = [&](uint32_t aByte) {
    return uint32_t(
        NS_ConvertUTF8toUTF16(Substring(aText, 0, aByte)).Length());
  };
  uint32_t at = aCaret;
  uint32_t covered = 0;
  const auto fill = [&](uint32_t aTo) {
    if (covered < aTo) {
      TextRange range;
      range.mStartOffset = covered;
      range.mEndOffset = aTo;
      range.mRangeType = TextRangeType::eRawClause;
      aRanges.AppendElement(range);
      covered = aTo;
    }
  };
  for (const PreeditClause& clause : aClauses) {
    TextRange range;
    range.mStartOffset = toUtf16(std::min<size_t>(clause.start, aText.Length()));
    range.mEndOffset = toUtf16(std::min<size_t>(clause.end, aText.Length()));
    if (range.mStartOffset < covered ||
        range.mEndOffset <= range.mStartOffset) {
      continue;
    }
    fill(range.mStartOffset);
    TextRangeStyle& style = range.mRangeStyle;
    style.mLineStyle = ToLineStyle(clause.underline);
    style.mDefinedStyles = TextRangeStyle::DEFINED_LINESTYLE;
    if (clause.has & CLAUSE_UNDERLINE) {
      style.mUnderlineColor = ToColor(clause.underline_color);
      style.mDefinedStyles |= TextRangeStyle::DEFINED_UNDERLINE_COLOR;
    }
    if (clause.has & CLAUSE_FOREGROUND) {
      style.mForegroundColor = ToColor(clause.foreground);
      style.mDefinedStyles |= TextRangeStyle::DEFINED_FOREGROUND_COLOR;
    }
    if (clause.has & CLAUSE_BACKGROUND) {
      style.mBackgroundColor = ToColor(clause.background);
      style.mDefinedStyles |= TextRangeStyle::DEFINED_BACKGROUND_COLOR;
    }
    if (range.mStartOffset == 0 && range.mEndOffset == aLength) {
      range.mRangeType = aCaret == aLength ? TextRangeType::eRawClause
                                           : TextRangeType::eSelectedClause;
    } else if (range.mStartOffset <= aCaret && aCaret < range.mEndOffset) {
      range.mRangeType = TextRangeType::eSelectedClause;
    } else {
      range.mRangeType = TextRangeType::eConvertedClause;
    }
    if (range.mRangeType == TextRangeType::eSelectedClause) {
      at = range.mStartOffset;
    }
    covered = range.mEndOffset;
    aRanges.AppendElement(range);
  }
  fill(aLength);
  TextRange caret;
  caret.mStartOffset = caret.mEndOffset = aCaret;
  caret.mRangeType = TextRangeType::eCaret;
  aRanges.AppendElement(caret);
  return at;
}

void SvalHostedWidget::OnText(const Msg& aMsg, const nsCString& aData) {
  if (mGone) {
    return;
  }
  RefPtr<SvalHostedWidget> kungFuDeathGrip(this);
  RefPtr<TextEventDispatcher> dispatcher = GetTextEventDispatcher();
  if (NS_FAILED(dispatcher->BeginNativeInputTransaction())) {
    return;
  }
  nsEventStatus status = nsEventStatus_eIgnore;
  if (aMsg.type == MSG_TEXT) {
    mComposedAt = 0;
    const NS_ConvertUTF8toUTF16 text(
        aData.IsEmpty() ? nsDependentCString(aMsg.text) : aData);
    if (dispatcher->IsComposing()) {
      dispatcher->CommitComposition(status, &text);
      return;
    }
    if (text.Length() == 1 && text[0] >= 0x20 && text[0] < 0x7F) {
      // A keyboard on the screen types with no key.
      WidgetKeyboardEvent event(true, eKeyDown, this);
      event.mKeyNameIndex = KEY_NAME_INDEX_USE_STRING;
      event.mKeyValue = text;
      event.mKeyCode = WidgetUtils::ComputeKeyCodeFromChar(text[0]);
      event.AssignEventTime(WidgetEventTime(TimeOf(aMsg)));
      dispatcher->DispatchKeyboardEvent(eKeyDown, event, status);
      if (!mGone && status != nsEventStatus_eConsumeNoDefault) {
        dispatcher->MaybeDispatchKeypressEvents(event, status);
      }
      if (!mGone) {
        event.mMessage = eKeyUp;
        status = nsEventStatus_eIgnore;
        dispatcher->DispatchKeyboardEvent(eKeyUp, event, status);
      }
      return;
    }
    WidgetContentCommandEvent insert(true, eContentCommandInsertText, this);
    insert.mString.emplace(text);
    DispatchEvent(&insert);
    return;
  }

  uint32_t count = 0;
  if (aData.Length() > sizeof(count)) {
    memcpy(&count, aData.BeginReading(), sizeof(count));
  }
  const size_t start = sizeof(count) + size_t(count) * sizeof(PreeditClause);
  nsCString bytes;
  if (start < aData.Length()) {
    bytes = Substring(aData, start);
  }
  const NS_ConvertUTF8toUTF16 text(bytes);
  if (text.IsEmpty()) {
    mComposedAt = 0;
    if (dispatcher->IsComposing()) {
      dispatcher->CommitComposition(status, &text);
    }
    return;
  }
  nsTArray<PreeditClause> clauses;
  clauses.SetLength(count);
  memcpy(clauses.Elements(), aData.BeginReading() + sizeof(count),
         count * sizeof(PreeditClause));
  // The window counts characters.
  uint32_t caret = 0;
  for (int32_t left = aMsg.count; left > 0 && caret < text.Length(); left--) {
    caret += NS_IS_SURROGATE_PAIR(text[caret], caret + 1 < text.Length()
                                                   ? text[caret + 1]
                                                   : 0)
                 ? 2
                 : 1;
  }
  auto ranges = MakeRefPtr<TextRangeArray>();
  mComposedAt = ToRanges(clauses, bytes, text.Length(), caret, *ranges);
  dispatcher->SetPendingComposition(text, ranges);
  dispatcher->FlushPendingComposition(status);
}

// ---- Closing menus and panels, which take no grab of the pointer

bool SvalHostedWidget::RollUp(const LayoutDeviceIntPoint& aPoint, bool aWheel) {
  nsIRollupListener* listener = GetActiveRollupListener();
  nsCOMPtr<nsIWidget> open = listener ? listener->GetRollupWidget() : nullptr;
  if (!open || open == this) {
    return false;
  }
  bool consumed = false;
  if (aWheel) {
    consumed = listener->ShouldConsumeOnMouseWheelEvent();
    if (!listener->ShouldRollupOnMouseWheelEvent()) {
      return consumed;
    }
  }
  nsIRollupListener::RollupOptions options;
  AutoTArray<nsIWidget*, 5> chain;
  const uint32_t sameType = listener->GetSubmenuWidgetChain(&chain);
  for (size_t i = 0; i < chain.Length(); i++) {
    if (chain[i] == this) {
      // A press in a menu that opened the last one leaves both open.
      if (i < sameType) {
        return consumed;
      }
      options.mCount = sameType;
      break;
    }
  }
  const LayoutDeviceIntPoint screenPoint = aPoint + WidgetToScreenOffset();
  if (!aWheel) {
    options.mPoint = &screenPoint;
  }
  return listener->Rollup(options) || consumed;
}

bool SvalHostedWidget::OpenPopupIsOver(nsIWidget* aWindow) {
  nsIRollupListener* listener = GetActiveRollupListener();
  nsCOMPtr<nsIWidget> open = listener ? listener->GetRollupWidget() : nullptr;
  return open && open->GetTopLevelWidget() == aWindow;
}

void SvalHostedWidget::RollUpAll(bool aFocusOnly) {
  if (nsIRollupListener* listener = GetActiveRollupListener()) {
    if (nsCOMPtr<nsIWidget> open = listener->GetRollupWidget()) {
      listener->Rollup({.mFocusOnly = aFocusOnly});
    }
  }
}

}  // namespace mozilla::widget
