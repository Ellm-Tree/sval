/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalClipboard.h"

#include "SvalWindowHost.h"
#include "imgIContainer.h"
#include "imgITools.h"
#include "mozilla/StaticPrefs_clipboard.h"
#include "nsComponentManagerUtils.h"
#include "nsContentUtils.h"
#include "nsIFile.h"
#include "nsIFileURL.h"
#include "nsNetUtil.h"
#include "nsPrimitiveHelpers.h"
#include "nsServiceManagerUtils.h"
#include "nsStringStream.h"
#include "nsISupportsPrimitives.h"

namespace mozilla::widget {

// The names applications know plain text by, the best first.
static constexpr nsLiteralCString kTextTypes[] = {
    "text/plain;charset=utf-8"_ns, "UTF8_STRING"_ns, "text/plain"_ns,
    "STRING"_ns, "TEXT"_ns};
static constexpr auto kFileListType = "text/uri-list"_ns;
// Other applications read HTML without this as Latin-1.
static constexpr auto kHTMLCharset =
    "<meta http-equiv=\"content-type\" content=\"text/html; charset=utf-8\">"_ns;

static uint32_t ToHost(nsIClipboard::ClipboardType aWhich) {
  return aWhich == nsIClipboard::kSelectionClipboard ? CLIPBOARD_SELECTION
                                                     : CLIPBOARD_COPY;
}

// The types another application may hold data for a flavor in.
static nsTArray<nsCString> TypesOf(const nsACString& aFlavor) {
  nsTArray<nsCString> types;
  if (aFlavor.EqualsLiteral(kTextMime)) {
    for (const auto& type : kTextTypes) {
      types.AppendElement(type);
    }
  } else if (aFlavor.EqualsLiteral(kFileMime)) {
    types.AppendElement(kFileListType);
  } else if (aFlavor.EqualsLiteral(kJPGImageMime)) {
    types.AppendElement(nsLiteralCString(kJPEGImageMime));
  } else {
    types.AppendElement(aFlavor);
  }
  return types;
}

SvalClipboard::SvalClipboard()
    : nsBaseClipboard(dom::ClipboardCapabilities(
          true /* supportsSelectionClipboard */,
          false /* supportsFindClipboard */,
          false /* supportsSelectionCache */)) {}

static bool ImageAsPNG(nsISupports* aData, nsCString& aBytes) {
  nsCOMPtr<imgIContainer> image = do_QueryInterface(aData);
  nsCOMPtr<imgITools> tools = do_GetService("@mozilla.org/image/tools;1");
  nsCOMPtr<nsIInputStream> stream;
  return image && tools &&
         NS_SUCCEEDED(tools->EncodeImage(image, nsLiteralCString(kPNGImageMime),
                                         u""_ns, getter_AddRefs(stream))) &&
         NS_SUCCEEDED(NS_ReadInputStreamToString(stream, aBytes, -1));
}

nsTArray<std::pair<nsCString, nsCString>> ToDesktopItems(
    nsITransferable* aTransferable) {
  nsTArray<nsCString> flavors;
  aTransferable->FlavorsTransferableCanExport(flavors);

  nsTArray<SvalWindowHost::ClipboardItem> items;
  bool hasImage = false;
  for (const auto& flavor : flavors) {
    // A file that is yet to be made has no data to hand over.
    if (StringBeginsWith(flavor, nsLiteralCString(kFilePromiseMime))) {
      continue;
    }
    nsCOMPtr<nsISupports> data;
    if (NS_FAILED(aTransferable->GetTransferData(flavor.get(),
                                                 getter_AddRefs(data))) ||
        !data) {
      continue;
    }
    if (nsContentUtils::IsFlavorImage(flavor)) {
      nsCString png;
      if (!hasImage && ImageAsPNG(data, png)) {
        hasImage = true;
        items.AppendElement(
            std::make_pair(nsCString(kPNGImageMime), std::move(png)));
      }
      continue;
    }
    if (flavor.EqualsLiteral(kFileMime)) {
      nsCOMPtr<nsIFile> file = do_QueryInterface(data);
      nsCOMPtr<nsIURI> uri;
      nsAutoCString spec;
      if (file && NS_SUCCEEDED(NS_NewFileURI(getter_AddRefs(uri), file)) &&
          NS_SUCCEEDED(uri->GetSpec(spec))) {
        spec.AppendLiteral("\r\n");
        items.AppendElement(std::make_pair(nsCString(kFileListType), spec));
      }
      continue;
    }
    const bool isText = flavor.EqualsLiteral(kTextMime);
    if (isText || flavor.EqualsLiteral(kHTMLMime)) {
      nsCOMPtr<nsISupportsString> string = do_QueryInterface(data);
      if (!string) {
        continue;
      }
      nsAutoString text;
      string->GetData(text);
      nsCString bytes;
      if (!isText) {
        bytes = kHTMLCharset;
      }
      AppendUTF16toUTF8(text, bytes);
      for (const auto& type : TypesOf(flavor)) {
        items.AppendElement(std::make_pair(type, bytes));
      }
      continue;
    }
    void* bytes = nullptr;
    uint32_t length = 0;
    nsPrimitiveHelpers::CreateDataFromPrimitive(flavor, data, &bytes, &length);
    if (bytes) {
      items.AppendElement(std::make_pair(
          flavor, nsCString(static_cast<const char*>(bytes), length)));
      free(bytes);
    }
  }
  return items;
}

NS_IMETHODIMP
SvalClipboard::SetNativeClipboardData(nsITransferable* aTransferable,
                                      ClipboardType aWhichClipboard) {
  nsTArray<SvalWindowHost::ClipboardItem> items = ToDesktopItems(aTransferable);
  if (items.IsEmpty()) {
    EmptyNativeClipboardData(aWhichClipboard);
    return NS_ERROR_FAILURE;
  }
  // Clipboard managers keep no history of what carries this.
  if (!StaticPrefs::clipboard_copyPrivateDataToClipboardCloudOrHistory() &&
      aTransferable->GetIsPrivateData()) {
    items.AppendElement(
        std::make_pair("x-kde-passwordManagerHint"_ns, "secret"_ns));
  }
  SvalWindowHost::SetClipboard(ToHost(aWhichClipboard), items);
  return NS_OK;
}

static void DecodeHTML(const nsCString& aBytes, nsString& aText) {
  const auto* bytes = reinterpret_cast<const uint8_t*>(aBytes.get());
  const size_t length = aBytes.Length();
  if (length >= 2 && bytes[0] == 0xFF && bytes[1] == 0xFE) {
    aText.SetLength((length - 2) / 2);
    memcpy(aText.BeginWriting(), bytes + 2, aText.Length() * 2);
    return;
  }
  CopyUTF8toUTF16(aBytes, aText);
}

Result<nsCOMPtr<nsISupports>, nsresult> SvalClipboard::GetNativeClipboardData(
    const nsACString& aFlavor, ClipboardType aWhichClipboard,
    uint64_t aThreshold) {
  return FromDesktop(ToHost(aWhichClipboard), aFlavor, aThreshold);
}

Result<nsCOMPtr<nsISupports>, nsresult> FromDesktop(uint32_t aWhich,
                                                    const nsACString& aFlavor,
                                                    uint64_t aThreshold) {
  const nsTArray<nsCString> held = SvalWindowHost::ClipboardTypes(aWhich);
  nsAutoCString types;
  for (const auto& type : TypesOf(aFlavor)) {
    if (held.Contains(type)) {
      if (!types.IsEmpty()) {
        types.Append('\n');
      }
      types.Append(type);
    }
  }
  nsCString bytes;
  if (types.IsEmpty() || !SvalWindowHost::ReadClipboard(aWhich, types, bytes)) {
    return nsCOMPtr<nsISupports>{};
  }

  nsCOMPtr<nsISupports> result;
  const bool isText = aFlavor.EqualsLiteral(kTextMime);
  if (isText || aFlavor.EqualsLiteral(kHTMLMime)) {
    nsString text;
    if (isText) {
      if (aThreshold && bytes.Length() * 2 > aThreshold) {
        return Err(NS_ERROR_CLIPBOARD_TOO_BIG);
      }
      // Some applications end it with a NUL, and some write \r\n.
      const int32_t end = bytes.FindChar('\0');
      if (end >= 0) {
        bytes.Truncate(end);
      }
      CopyUTF8toUTF16(bytes, text);
      nsContentUtils::PlatformToDOMLineBreaks(text);
    } else {
      DecodeHTML(bytes, text);
    }
    nsPrimitiveHelpers::CreatePrimitiveForData(
        aFlavor, reinterpret_cast<const char*>(text.get()), text.Length() * 2,
        getter_AddRefs(result));
    return result;
  }
  if (nsContentUtils::IsFlavorImage(aFlavor)) {
    nsCOMPtr<nsIInputStream> stream;
    MOZ_TRY(NS_NewCStringInputStream(getter_AddRefs(stream), std::move(bytes)));
    return nsCOMPtr<nsISupports>(std::move(stream));
  }
  if (aFlavor.EqualsLiteral(kFileMime)) {
    for (const auto& line : bytes.Split('\n')) {
      nsAutoCString address(line);
      address.Trim("\r ");
      nsCOMPtr<nsIURI> uri;
      nsCOMPtr<nsIFile> file;
      if (address.IsEmpty() || address.First() == '#' ||
          NS_FAILED(NS_NewURI(getter_AddRefs(uri), address))) {
        continue;
      }
      if (nsCOMPtr<nsIFileURL> url = do_QueryInterface(uri)) {
        url->GetFile(getter_AddRefs(file));
        return nsCOMPtr<nsISupports>(std::move(file));
      }
    }
    return nsCOMPtr<nsISupports>{};
  }
  nsPrimitiveHelpers::CreatePrimitiveForData(
      aFlavor, bytes.get(), bytes.Length(), getter_AddRefs(result));
  return result;
}

nsresult SvalClipboard::EmptyNativeClipboardData(
    ClipboardType aWhichClipboard) {
  SvalWindowHost::SetClipboard(ToHost(aWhichClipboard), {});
  return NS_OK;
}

Result<int32_t, nsresult> SvalClipboard::GetNativeClipboardSequenceNumber(
    ClipboardType aWhichClipboard) {
  return SvalWindowHost::ClipboardChanges(ToHost(aWhichClipboard));
}

Result<bool, nsresult> SvalClipboard::HasNativeClipboardDataMatchingFlavors(
    const nsTArray<nsCString>& aFlavorList, ClipboardType aWhichClipboard) {
  for (const auto& flavor : aFlavorList) {
    if (DesktopHas(ToHost(aWhichClipboard), flavor)) {
      return true;
    }
  }
  return false;
}

bool DesktopHas(uint32_t aWhich, const nsACString& aFlavor) {
  const nsTArray<nsCString> held = SvalWindowHost::ClipboardTypes(aWhich);
  for (const auto& type : TypesOf(aFlavor)) {
    if (held.Contains(type)) {
      return true;
    }
  }
  return false;
}

}  // namespace mozilla::widget
