/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalClipboard_h_
#define SvalClipboard_h_

#include <utility>

#include "nsBaseClipboard.h"

namespace mozilla::widget {

// What a transferable holds, in the types other applications know.
nsTArray<std::pair<nsCString, nsCString>> ToDesktopItems(
    nsITransferable* aTransferable);

// Data of aFlavor from a clipboard of sval-window's, or null when it has none.
Result<nsCOMPtr<nsISupports>, nsresult> FromDesktop(uint32_t aWhich,
                                                    const nsACString& aFlavor,
                                                    uint64_t aThreshold = 0);

// Whether a clipboard of sval-window's has data that FromDesktop can turn
// into aFlavor.
bool DesktopHas(uint32_t aWhich, const nsACString& aFlavor);

// The desktop's clipboards, which sval-window reaches through GTK. What Sval
// copies is handed over whole, so it outlives the page it came from.
class SvalClipboard final : public nsBaseClipboard {
 public:
  SvalClipboard();

  Result<int32_t, nsresult> GetNativeClipboardSequenceNumber(
      ClipboardType aWhichClipboard) override;

 protected:
  NS_IMETHOD SetNativeClipboardData(nsITransferable* aTransferable,
                                    ClipboardType aWhichClipboard) override;
  Result<nsCOMPtr<nsISupports>, nsresult> GetNativeClipboardData(
      const nsACString& aFlavor, ClipboardType aWhichClipboard,
      uint64_t aThreshold) override;
  nsresult EmptyNativeClipboardData(ClipboardType aWhichClipboard) override;
  Result<bool, nsresult> HasNativeClipboardDataMatchingFlavors(
      const nsTArray<nsCString>& aFlavorList,
      ClipboardType aWhichClipboard) override;

 private:
  ~SvalClipboard() = default;
};

}  // namespace mozilla::widget

#endif
