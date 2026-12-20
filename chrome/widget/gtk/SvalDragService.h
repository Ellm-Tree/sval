/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalDragService_h_
#define SvalDragService_h_

#include "SvalWindowProtocol.h"
#include "nsBaseDragService.h"
#include "nsIArray.h"

namespace mozilla::widget {

class SvalHostedWidget;

// A drag that is over one of Sval's windows or started in one. GTK moves it,
// and its data goes through sval-window as a clipboard's does.
class SvalDragSession final : public nsBaseDragSession {
 public:
  NS_IMETHOD GetNumDropItems(uint32_t* aNumItems) override;
  NS_IMETHOD GetData(nsITransferable* aTransferable,
                     uint32_t aItemIndex) override;
  NS_IMETHOD IsDataFlavorSupported(const char* aFlavor, bool* aResult) override;
  NS_IMETHOD UpdateDragEffect() override;

  MOZ_CAN_RUN_SCRIPT void OnMessage(SvalHostedWidget* aWidget,
                                    const Msg& aMsg);
  MOZ_CAN_RUN_SCRIPT void OnDone(const Msg& aMsg);
  bool IsFromSval() const { return !!mItems; }

 protected:
  MOZ_CAN_RUN_SCRIPT nsresult InvokeDragSessionImpl(
      nsIWidget* aWidget, nsIArray* aTransferables,
      const Maybe<CSSIntRegion>& aRegion, uint32_t aActionType) override;

 private:
  MOZ_CAN_RUN_SCRIPT void OnMotion(SvalHostedWidget* aWidget, const Msg& aMsg);
  MOZ_CAN_RUN_SCRIPT void Leave(uint32_t aModifiers);
  void SendPicture(SvalHostedWidget* aWidget, uint32_t aActions);
  uint32_t DropAction() const;
  const nsTArray<nsCString>& Addresses();

  // What is dragged, when the drag started in Sval.
  nsCOMPtr<nsIArray> mItems;
  // The window or popup the drag is over.
  RefPtr<SvalHostedWidget> mTarget;
  LayoutDeviceIntPoint mPoint;
  // The files and links another application drags.
  Maybe<nsTArray<nsCString>> mAddresses;
};

class SvalDragService final : public nsBaseDragService {
 public:
  // Main thread. Null where Sval is not hosted.
  static SvalDragService* Get();
  // Whether what is being dragged comes from one of Sval's windows.
  static bool DragsFromSval();

  MOZ_CAN_RUN_SCRIPT void OnMessage(SvalHostedWidget* aWidget,
                                    const Msg& aMsg);
  // The drag Sval started is over, whether or not its window is still there.
  MOZ_CAN_RUN_SCRIPT void OnDone(const Msg& aMsg);
  // The widget the drag began in, which stays open until it is over: a
  // desktop ends a drag whose window goes.
  void SetSource(SvalHostedWidget* aSource);

 protected:
  already_AddRefed<nsIDragSession> CreateDragSession() override;

 private:
  RefPtr<SvalHostedWidget> mSource;
};

// The drag service for components.conf.
already_AddRefed<nsBaseDragService> GetDragService();

}  // namespace mozilla::widget

#endif
