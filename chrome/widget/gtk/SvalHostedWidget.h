/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalHostedWidget_h_
#define SvalHostedWidget_h_

#include <map>

#include "HeadlessWidget.h"
#include "SvalWindowHost.h"
#include "mozilla/TextEventDispatcherListener.h"
#include "mozilla/dom/Touch.h"

namespace mozilla::widget {

// A window or popup of Sval's that sval-window shows. The widget keeps what
// Gecko asks of it and sends that on; the window's size and state come back
// from GTK, which alone decides them.
class SvalHostedWidget final : public HeadlessWidget {
 public:
  SvalHostedWidget();

  nsresult Create(nsIWidget* aParent, const LayoutDeviceIntRect& aRect,
                  const widget::InitData& aInitData) override;
  using nsIWidget::Create;
  void Destroy() override;
  void Show(bool aState) override;
  void Move(const DesktopPoint& aPoint) override;
  void Resize(const DesktopSize& aSize, bool aRepaint) override;
  void Resize(const DesktopRect& aRect, bool aRepaint) override;
  void SetSizeMode(nsSizeMode aMode) override;
  nsresult MakeFullScreen(bool aFullScreen) override;
  void SetSizeConstraints(const SizeConstraints& aConstraints) override;
  nsresult SetTitle(const nsAString& aTitle) override;
  void SetCursor(const Cursor& aCursor) override;
  void LockNativePointer(NativePointerLockMode aMode) override;
  void UnlockNativePointer() override;
  nsresult SynthesizeNativeMouseMove(
      LayoutDeviceIntPoint aPoint,
      nsISynthesizedEventCallback* aCallback) override;
  // Mozilla's tests make their mouse by this, which takes the real one's way.
  nsresult SynthesizeNativeMouseEvent(
      LayoutDeviceIntPoint aPoint, NativeMouseMessage aNativeMessage,
      MouseButton aButton, NativeModifiers aModifierFlags,
      nsISynthesizedEventCallback* aCallback) override;
  void SetMicaBackdrop(bool aEnabled) override;
  void SetWindowShape(const WindowShape& aShape) override;
  void SetInputRegion(const InputRegion& aRegion) override {
    if (mMargin != aRegion.mMargin) {
      mMargin = aRegion.mMargin;
      SendPlace();
    }
    SendBlur();
  }
  void SetFocus(Raise aRaise, dom::CallerType aCallerType) override;
  void UpdateWindowDraggingRegion(
      const LayoutDeviceIntRegion& aRegion) override {
    mDraggingRegion = aRegion;
  }
  void UpdateOpaqueRegion(const LayoutDeviceIntRegion& aRegion) override;
  void SetInputContext(const InputContext& aContext,
                       const InputContextAction& aAction) override;
  TransparencyMode GetTransparencyMode() override {
    return TransparencyMode::Transparent;
  }
  DesktopToLayoutDeviceScale GetDesktopToDeviceScale() const override {
    return DesktopToLayoutDeviceScale(float(Scale()));
  }
  double GetDefaultScaleInternal() override { return Scale(); }
  float GetDPI() override { return float(96.0 * Scale()); }
  TextEventDispatcherListener* GetNativeTextEventDispatcherListener() override;

  already_AddRefed<Screen> GetWidgetScreen() override;
  uint32_t GetMaxTouchPoints() const override;
  void* GetNativeData(uint32_t aDataType) override;
  // Whether something in the popup is being dragged, which keeps it open.
  void SetIsDragSource(bool aIsSource);
  Screen* OwnScreen() const { return mShown ? mScreen.get() : nullptr; }

  uint32_t SvalView() const override { return mView; }
  MOZ_CAN_RUN_SCRIPT_BOUNDARY void OnHostMessage(const Msg& aMsg);
  // What the input method wrote, or is writing, with the file attached.
  MOZ_CAN_RUN_SCRIPT_BOUNDARY void OnText(const Msg& aMsg,
                                          const nsCString& aData);
  // The window a popup is over, or the window itself.
  SvalHostedWidget* Window() const;
  // Tells the input method where its text goes.
  MOZ_CAN_RUN_SCRIPT_BOUNDARY void SendInputPlace();
  MOZ_CAN_RUN_SCRIPT bool GetEditCommands(
      NativeKeyBindingsType aType, const WidgetKeyboardEvent& aEvent,
      nsTArray<CommandInt>& aCommands) override;
  void SetWindowClass(const nsAString& aType, const nsAString& aClass,
                      const nsAString& aName) override;

  // Has the window's accessible tree made if it is the active one and a
  // screen reader runs.
  void StartAccessibility();

  // For a drag over the widget (SvalDragSession).
  static Modifiers ToModifiers(uint32_t aState);
  LayoutDeviceIntPoint ToDevice(double aX, double aY) const;
  void DispatchDragEvent(EventMessage aMessage,
                         const LayoutDeviceIntPoint& aPoint,
                         Modifiers aModifiers);

 private:
  ~SvalHostedWidget();

  bool IsPopupWindow() const { return mWindowType == WindowType::Popup; }
  double Scale() const;
  void Present(bool aBehind = false);
  void SendPlace();
  void SendMinimum();
  void SendTitle();
  void SendBlur();
  void SendOpaque();
  void SendCursor();
  void TitlebarClick(bool aDouble);
  void SendSizeMode(nsSizeMode aWas);
  void OnSize(const Msg& aMsg);
  void OnState(uint32_t aState);
  void OnScreen(const Msg& aMsg);
  void OnMouse(const Msg& aMsg);
  // The mouse moved while a page holds the pointer.
  void OnLockedMove(const Msg& aMsg, double aX, double aY);
  void OnScroll(const Msg& aMsg);
  void OnPan(const Msg& aMsg);
  void OnPinch(const Msg& aMsg);
  void OnTouch(const Msg& aMsg);
  void OnKey(const Msg& aMsg);
  // The commands of keys that have one, and the menu a key opens. True when
  // the key types nothing more.
  bool OnCommandKey(const Msg& aMsg, KeyNameIndex aName);
  // Closes the open menus and panels a press or scroll at aPoint of this
  // widget falls outside. True when the press goes no further.
  bool RollUp(const LayoutDeviceIntPoint& aPoint, bool aWheel);
  // aFocusOnly when only the focus changed, which an extension's popup
  // outlives.
  static void RollUpAll(bool aFocusOnly = false);
  static bool OpenPopupIsOver(nsIWidget* aWindow);

  uint32_t mView = 0;
  // The window a popup is over, which its position is measured from.
  RefPtr<SvalHostedWidget> mOver;
  double mScale = 1.0;
  RefPtr<Screen> mScreen;
  bool mShown = false;
  bool mActive = false;
  // What the window was last asked for, or said of itself since.
  nsSizeMode mAskedMode = nsSizeMode_Normal;
  nsSizeMode mModeBeforeFullScreen = nsSizeMode_Normal;
  bool mGone = false;
  nsCString mCursor;
  Cursor mPicture;
  nsCString mTitle;
  nsCString mClass;
  DesktopIntSize mMinimum;
  // Whether what is behind the widget is blurred, and the part of a popup
  // that shows it.
  bool mBlur = false;
  nsTArray<nsTArray<LayoutDevicePoint>> mBlurRings;
  // The room around a menu that holds its shadow.
  LayoutDeviceIntCoord mMargin = 0;
  LayoutDeviceIntRegion mDraggingRegion;
  LayoutDeviceIntRegion mOpaqueRegion;
  // Where the pointer is for a page that holds it, and the part of a pixel the
  // page has yet to hear it moved.
  Maybe<LayoutDeviceIntPoint> mLockedAt;
  double mLockedRestX = 0, mLockedRestY = 0;
  // The pointer's last place in the window, in logical pixels.
  double mPointerX = 0, mPointerY = 0;
  // The MOD_BUTTON bits a test's mouse holds.
  uint32_t mTestButtons = 0;
  // Where a pinch is, and how far apart its fingers were last.
  ScreenPoint mPinchFocus;
  float mPinchSpan = 1.0f;
  std::map<int32_t, RefPtr<dom::Touch>> mTouches;
  RefPtr<TextEventDispatcherListener> mTextListener;
  // Where in the composed text the part being worked on starts.
  uint32_t mComposedAt = 0;
};

}  // namespace mozilla::widget

#endif
