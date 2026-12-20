/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalDragService.h"

#include <unistd.h>

#include "FileTransferPortal.h"
#include "SvalClipboard.h"
#include "SvalHostedWidget.h"
#include "SvalWindowHost.h"
#include "mozilla/ClearOnShutdown.h"
#include "mozilla/StaticPtr.h"
#include "mozilla/dom/DataTransfer.h"
#include "mozilla/gfx/2D.h"
#include "mozilla/gfx/DataSurfaceHelpers.h"
#include "nsArrayUtils.h"
#include "nsContentUtils.h"
#include "nsDragService.h"
#include "nsIFile.h"
#include "nsIFileURL.h"
#include "nsISupportsPrimitives.h"
#include "nsMenuPopupFrame.h"
#include "nsITransferable.h"
#include "nsNetUtil.h"
#include "nsPresContext.h"
#include "nsPrimitiveHelpers.h"

namespace mozilla::widget {

using namespace gfx;

static constexpr auto kAddressList = "text/uri-list"_ns;
// A key to the files, from an application in a sandbox whose list of
// addresses may name places only it can see.
static constexpr nsLiteralCString kSandboxFiles[] = {
    "application/vnd.portal.files"_ns,
    "application/vnd.portal.filetransfer"_ns,
};

static StaticRefPtr<SvalDragService> sService;

SvalDragService* SvalDragService::Get() {
  MOZ_ASSERT(NS_IsMainThread());
  if (!sService && SvalWindowHost::IsHosted()) {
    sService = new SvalDragService();
    ClearOnShutdown(&sService);
  }
  return sService;
}

bool SvalDragService::DragsFromSval() {
  const SvalDragService* service = Get();
  const auto* session =
      service ? static_cast<const SvalDragSession*>(
                    service->mCurrentParentDragSession.get())
              : nullptr;
  return session && session->IsFromSval();
}

already_AddRefed<nsBaseDragService> GetDragService() {
  if (RefPtr<nsBaseDragService> service = SvalDragService::Get()) {
    return service.forget();
  }
  return nsDragService::GetInstance();
}

already_AddRefed<nsIDragSession> SvalDragService::CreateDragSession() {
  return MakeAndAddRef<SvalDragSession>();
}

void SvalDragService::OnMessage(SvalHostedWidget* aWidget, const Msg& aMsg) {
  const bool arrives =
      aMsg.type == MSG_DRAG_MOTION || aMsg.type == MSG_DRAG_DROP;
  RefPtr<SvalDragSession> session =
      static_cast<SvalDragSession*>(mCurrentParentDragSession.get());
  // Another application's drag is never taken for one of Sval's that ended
  // unheard.
  if (arrives && session && session->IsFromSval() && !aMsg.count) {
    session->EndDragSession(false, 0);
    session = nullptr;
  }
  if (arrives && !session) {
    session = static_cast<SvalDragSession*>(StartDragSession(aWidget));
  }
  if (session) {
    session->OnMessage(aWidget, aMsg);
  }
  if (aMsg.type == MSG_DRAG_DROP) {
    SvalWindowHost::Send({.type = MSG_DRAG_FINISH, .view = aMsg.view});
  }
}

void SvalDragService::SetSource(SvalHostedWidget* aSource) {
  if (mSource) {
    mSource->SetIsDragSource(false);
  }
  mSource = aSource;
  if (mSource) {
    mSource->SetIsDragSource(true);
  }
}

void SvalDragService::OnDone(const Msg& aMsg) {
  SetSource(nullptr);
  if (RefPtr<SvalDragSession> session =
          static_cast<SvalDragSession*>(mCurrentParentDragSession.get())) {
    session->OnDone(aMsg);
  }
}

// ---- What is dragged

static nsTArray<nsCString> SandboxFiles(const nsCString& aKey) {
  nsTArray<nsCString> addresses;
  // GTK 3 puts addresses here in place of the key for what is no file, and
  // they are in the plain list too.
  nsCOMPtr<nsIURI> uri;
  if (aKey.IsEmpty() || NS_SUCCEEDED(NS_NewURI(getter_AddRefs(uri), aKey))) {
    return addresses;
  }
  FileTransferPortal* portal = FileTransferPortal::GetPortal();
  if (!portal) {
    return addresses;
  }
  const GUniquePtr<char*> files = portal->RetrieveFilesSync(aKey.get());
  for (char** file = files.get(); file && *file; file++) {
    addresses.AppendElement(*file);
  }
  return addresses;
}

static bool DesktopHasAddresses() {
  return DesktopHas(CLIPBOARD_DRAG, kAddressList) ||
         DesktopHas(CLIPBOARD_DRAG, kSandboxFiles[0]) ||
         DesktopHas(CLIPBOARD_DRAG, kSandboxFiles[1]);
}

const nsTArray<nsCString>& SvalDragSession::Addresses() {
  if (!mAddresses) {
    mAddresses.emplace();
    for (const auto& type : kSandboxFiles) {
      nsCString key;
      if (DesktopHas(CLIPBOARD_DRAG, type) &&
          SvalWindowHost::ReadClipboard(CLIPBOARD_DRAG, type, key)) {
        *mAddresses = SandboxFiles(key);
        if (!mAddresses->IsEmpty()) {
          return *mAddresses;
        }
      }
    }
    nsCString list;
    if (DesktopHas(CLIPBOARD_DRAG, kAddressList) &&
        SvalWindowHost::ReadClipboard(CLIPBOARD_DRAG, kAddressList, list)) {
      for (const auto& line : list.Split('\n')) {
        nsAutoCString address(line);
        address.Trim("\r ");
        if (!address.IsEmpty() && address.First() != '#') {
          mAddresses->AppendElement(address);
        }
      }
    }
  }
  return *mAddresses;
}

NS_IMETHODIMP
SvalDragSession::GetNumDropItems(uint32_t* aNumItems) {
  if (mItems) {
    return mItems->GetLength(aNumItems);
  }
  *aNumItems = std::max<uint32_t>(1, Addresses().Length());
  return NS_OK;
}

static bool IsAddress(const nsACString& aFlavor) {
  return aFlavor.EqualsLiteral(kURLMime) || aFlavor.EqualsLiteral(kFileMime);
}

NS_IMETHODIMP
SvalDragSession::IsDataFlavorSupported(const char* aFlavor, bool* aResult) {
  *aResult = false;
  const nsDependentCString flavor(aFlavor);
  if (!mItems) {
    *aResult =
        DesktopHas(CLIPBOARD_DRAG, flavor) ||
        (IsAddress(flavor) && DesktopHasAddresses());
    return NS_OK;
  }
  uint32_t count = 0;
  mItems->GetLength(&count);
  for (uint32_t i = 0; i < count && !*aResult; i++) {
    if (nsCOMPtr<nsITransferable> item = do_QueryElementAt(mItems, i)) {
      nsTArray<nsCString> flavors;
      item->FlavorsTransferableCanExport(flavors);
      *aResult = flavors.Contains(flavor);
    }
  }
  return NS_OK;
}

// A file, or a link as its address and title, of an address another
// application dragged.
static nsCOMPtr<nsISupports> FromAddress(const nsACString& aAddress,
                                         const nsACString& aFlavor) {
  if (aFlavor.EqualsLiteral(kFileMime)) {
    nsCOMPtr<nsIURI> uri;
    nsCOMPtr<nsIFile> file;
    if (NS_SUCCEEDED(NS_NewURI(getter_AddRefs(uri), aAddress))) {
      if (nsCOMPtr<nsIFileURL> url = do_QueryInterface(uri)) {
        url->GetFile(getter_AddRefs(file));
      }
    }
    return file;
  }
  const NS_ConvertUTF8toUTF16 address(aAddress);
  const nsString link = address + u"\n"_ns + address;
  nsCOMPtr<nsISupports> data;
  nsPrimitiveHelpers::CreatePrimitiveForData(
      aFlavor, reinterpret_cast<const char*>(link.get()), link.Length() * 2,
      getter_AddRefs(data));
  return data;
}

NS_IMETHODIMP
SvalDragSession::GetData(nsITransferable* aTransferable, uint32_t aItemIndex) {
  NS_ENSURE_ARG(aTransferable);
  nsTArray<nsCString> flavors;
  MOZ_TRY(aTransferable->FlavorsTransferableCanImport(flavors));
  nsCOMPtr<nsITransferable> item;
  if (mItems) {
    item = do_QueryElementAt(mItems, aItemIndex);
  }
  bool found = false;
  for (const auto& flavor : flavors) {
    nsCOMPtr<nsISupports> data;
    if (mItems) {
      if (item) {
        (void)item->GetTransferData(flavor.get(), getter_AddRefs(data));
      }
    } else if (IsAddress(flavor) && aItemIndex < Addresses().Length()) {
      data = FromAddress(Addresses()[aItemIndex], flavor);
    } else if (aItemIndex == 0) {
      data = FromDesktop(CLIPBOARD_DRAG, flavor).unwrapOr(nullptr);
    }
    if (data &&
        NS_SUCCEEDED(aTransferable->SetTransferData(flavor.get(), data))) {
      found = true;
      // A picture often has an address too, which is wanted with it.
      if (!nsContentUtils::IsFlavorImage(flavor)) {
        return NS_OK;
      }
    }
  }
  return found ? NS_OK : NS_ERROR_FAILURE;
}

// ---- A drag that starts in Sval

// The address of a link another application may be given, or nothing. A page
// chooses what its drags hold, so an address that names a file, a script or
// the inside of a browser stays in Sval. A file dragged from Sval's own
// interface has a flavor of its own.
static nsCString LinkOf(nsITransferable* aTransferable, nsString& aTitle) {
  nsCOMPtr<nsISupports> data;
  aTransferable->GetTransferData(kURLMime, getter_AddRefs(data));
  nsCOMPtr<nsISupportsString> string = do_QueryInterface(data);
  if (!string) {
    return ""_ns;
  }
  nsAutoString link;
  string->GetData(link);
  const int32_t end = link.FindChar('\n');
  nsCOMPtr<nsIURI> uri;
  nsAutoCString address;
  if (NS_FAILED(NS_NewURI(getter_AddRefs(uri),
                          Substring(link, 0, end < 0 ? link.Length() : end))) ||
      NS_FAILED(uri->GetSpec(address))) {
    return ""_ns;
  }
  for (const char* scheme : {"https", "http", "ftp", "mailto"}) {
    if (uri->SchemeIs(scheme)) {
      aTitle = end < 0 ? EmptyString() : nsString(Substring(link, end + 1));
      aTitle.ReplaceChar(u"\r\n", u' ');
      return nsCString(address);
    }
  }
  return ""_ns;
}

nsresult SvalDragSession::InvokeDragSessionImpl(
    nsIWidget* aWidget, nsIArray* aTransferables,
    const Maybe<CSSIntRegion>& aRegion, uint32_t aActionType) {
  NS_ENSURE_ARG(aTransferables);
  mItems = aTransferables;
  mRegion = aRegion;

  nsTArray<SvalWindowHost::ClipboardItem> items;
  nsCString addresses;
  uint32_t count = 0;
  mItems->GetLength(&count);
  for (uint32_t i = 0; i < count; i++) {
    nsCOMPtr<nsITransferable> transferable = do_QueryElementAt(mItems, i);
    if (!transferable) {
      continue;
    }
    nsString title;
    const nsCString link = LinkOf(transferable, title);
    nsCString address;
    for (auto& entry : ToDesktopItems(transferable)) {
      if (entry.first.Equals(kAddressList)) {
        address = entry.second;
      } else if (i == 0 && !StringBeginsWith(entry.first,
                                             nsLiteralCString(kURLMime))) {
        items.AppendElement(std::move(entry));
      }
    }
    if (i == 0 && !link.IsEmpty()) {
      // Made again from the address that was checked: the page's own text may
      // hold others after it.
      const nsString pair = NS_ConvertUTF8toUTF16(link) + u"\n"_ns + title;
      items.AppendElement(std::make_pair(
          nsCString(kURLMime),
          nsCString(reinterpret_cast<const char*>(pair.get()),
                    pair.Length() * sizeof(char16_t))));
    }
    if (address.IsEmpty() && !link.IsEmpty()) {
      // Other applications know a link as a list of addresses.
      address = link + "\r\n"_ns;
    }
    addresses.Append(address);
  }
  if (!addresses.IsEmpty()) {
    items.AppendElement(std::make_pair(nsCString(kAddressList), addresses));
  }
  if (items.IsEmpty()) {
    return NS_ERROR_FAILURE;
  }
  SvalWindowHost::AddToClipboard(CLIPBOARD_DRAG, items);
  // Not known until the drop, and a drop outside Sval leaves it so.
  mEndDragPoint = LayoutDeviceIntPoint(-1, -1);
  SvalDragService::Get()->SetSource(static_cast<SvalHostedWidget*>(aWidget));
  SendPicture(static_cast<SvalHostedWidget*>(aWidget), aActionType);
  return NS_OK;
}

void SvalDragSession::SendPicture(SvalHostedWidget* aWidget,
                                  uint32_t aActions) {
  Msg msg = {.type = MSG_DRAG_START,
             .view = aWidget->SvalView(),
             .scale = aWidget->GetDesktopToDeviceScale().scale,
             .code = aActions & (DRAG_COPY | DRAG_MOVE | DRAG_LINK)};
  int file = -1;
  LayoutDeviceIntRect rect;
  nsPresContext* context = nullptr;
  RefPtr<SourceSurface> surface;
  if (mHasImage || mSelection) {
    DrawDrag(mSourceNode, mRegion, mScreenPosition, &rect, &surface, &context);
  }
  if (context && mDragPopup) {
    OpenDragPopup();
    nsMenuPopupFrame* frame = do_QueryFrame(mDragPopup->GetPrimaryFrame());
    if (nsIWidget* popup = frame ? frame->GetWidget() : nullptr) {
      const auto point = LayoutDeviceIntPoint::Round(
          mScreenPosition * context->CSSToDevPixelScale());
      msg.parent = static_cast<SvalHostedWidget*>(popup)->SvalView();
      msg.x = point.x - rect.x;
      msg.y = point.y - rect.y;
      SvalWindowHost::Send(msg);
      return;
    }
  }
  RefPtr<DataSourceSurface> picture =
      surface && context ? surface->GetDataSurface() : nullptr;
  if (picture && picture->GetFormat() != SurfaceFormat::B8G8R8A8) {
    picture = CreateDataSourceSurfaceByCloning(picture);
  }
  if (picture && (picture->GetFormat() == SurfaceFormat::B8G8R8A8 ||
                  picture->GetFormat() == SurfaceFormat::B8G8R8X8)) {
    const bool opaque = picture->GetFormat() == SurfaceFormat::B8G8R8X8;
    const DataSourceSurface::ScopedMap map(picture, DataSourceSurface::READ);
    const IntSize size = picture->GetSize();
    nsCString bytes;
    if (map.IsMapped() &&
        bytes.SetLength(size_t(size.width) * 4 * size.height, fallible)) {
      for (int32_t y = 0; y < size.height; y++) {
        char* row = bytes.BeginWriting() + size_t(size.width) * 4 * y;
        memcpy(row, map.GetData() + ptrdiff_t(map.GetStride()) * y,
               size_t(size.width) * 4);
        for (int32_t x = 0; opaque && x < size.width; x++) {
          row[x * 4 + 3] = char(0xFF);
        }
      }
      file = SvalWindowHost::MakeFile(bytes);
      const auto point = LayoutDeviceIntPoint::Round(
          mScreenPosition * context->CSSToDevPixelScale());
      msg.width = size.width;
      msg.height = size.height;
      msg.x = point.x - rect.x;
      msg.y = point.y - rect.y;
    }
  }
  SvalWindowHost::Send(msg, file);
  if (file >= 0) {
    close(file);
  }
}

// ---- A drag over Sval

uint32_t SvalDragSession::DropAction() const {
  if (!mCanDrop) {
    return 0;
  }
  return mDragAction & DRAG_COPY   ? DRAG_COPY
         : mDragAction & DRAG_LINK ? DRAG_LINK
                                   : DRAG_MOVE;
}

NS_IMETHODIMP
SvalDragSession::UpdateDragEffect() {
  if (mTarget) {
    SvalWindowHost::Send({.type = MSG_DRAG_STATUS,
                          .view = mTarget->SvalView(),
                          .code = DropAction()});
  }
  return NS_OK;
}

void SvalDragSession::OnMotion(SvalHostedWidget* aWidget, const Msg& aMsg) {
  const Modifiers modifiers = SvalHostedWidget::ToModifiers(aMsg.state);
  if (mTarget && mTarget != aWidget) {
    RefPtr<SvalHostedWidget> left = mTarget;
    left->DispatchDragEvent(eDragExit, mPoint, modifiers);
  }
  if (aMsg.down && !mItems) {
    mAddresses.reset();
  }
  mTarget = aWidget;
  mPoint = aWidget->ToDevice(aMsg.x, aMsg.y);

  // The keys choose among what the source allows. Without them, Sval's own
  // things move and others' are copied.
  const uint32_t allowed = aMsg.code;
  const bool control = modifiers & MODIFIER_CONTROL;
  const bool shift = modifiers & MODIFIER_SHIFT;
  const uint32_t wanted = control && shift ? DRAG_LINK
                          : control        ? DRAG_COPY
                          : shift || mItems ? DRAG_MOVE
                                            : DRAG_COPY;
  SetDragAction(allowed & wanted      ? wanted
                : allowed & DRAG_COPY ? DRAG_COPY
                : allowed & DRAG_MOVE ? DRAG_MOVE
                                      : allowed & DRAG_LINK);
  TakeDragEventDispatchedToChildProcess();
  if (mItems) {
    FireDragEventAtSource(eDrag, modifiers);
  }
  aWidget->DispatchDragEvent(eDragOver, mPoint, modifiers);
  // A page in another process answers later, through UpdateDragEffect.
  if (!TakeDragEventDispatchedToChildProcess()) {
    UpdateDragEffect();
  }
}

void SvalDragSession::Leave(uint32_t aModifiers) {
  if (RefPtr<SvalHostedWidget> left = mTarget.forget()) {
    left->DispatchDragEvent(eDragExit, mPoint, aModifiers);
  }
}

void SvalDragSession::OnDone(const Msg& aMsg) {
  RefPtr<SvalDragSession> kungFuDeathGrip(this);
  // The drop on Sval itself has ended it already.
  if (!mItems || !mDoingDrag) {
    return;
  }
  mUserCancelled = aMsg.down;
  if (RefPtr<dom::DataTransfer> transfer = mDataTransfer) {
    transfer->SetDropEffectInt(aMsg.code);
  }
  Leave(0);
  EndDragSession(true, 0);
}

void SvalDragSession::OnMessage(SvalHostedWidget* aWidget, const Msg& aMsg) {
  RefPtr<SvalDragSession> kungFuDeathGrip(this);
  const Modifiers modifiers = SvalHostedWidget::ToModifiers(aMsg.state);
  switch (aMsg.type) {
    case MSG_DRAG_MOTION:
      OnMotion(aWidget, aMsg);
      break;
    case MSG_DRAG_LEAVE:
      if (mTarget == aWidget) {
        Leave(modifiers);
        // One that started elsewhere is over until it comes back.
        if (!mItems) {
          EndDragSession(false, modifiers);
        }
      }
      break;
    case MSG_DRAG_DROP: {
      if (mTarget != aWidget || mPoint != aWidget->ToDevice(aMsg.x, aMsg.y)) {
        OnMotion(aWidget, aMsg);
      }
      SetDragEndPoint(mPoint);
      const uint32_t action = DropAction();
      aWidget->DispatchDragEvent(action ? eDrop : eDragExit, mPoint, modifiers);
      SvalWindowHost::Send({.type = MSG_DRAG_FINISH,
                            .view = aWidget->SvalView(),
                            .code = action});
      mTarget = nullptr;
      EndDragSession(true, modifiers);
      break;
    }
    default:
      break;
  }
}

}  // namespace mozilla::widget
