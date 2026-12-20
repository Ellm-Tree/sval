/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalDialog_h_
#define SvalDialog_h_

#include <functional>

#include "mozilla/Maybe.h"
#include "nsCOMPtr.h"
#include "nsColor.h"
#include "nsIFile.h"
#include "nsString.h"
#include "nsTArray.h"

class nsIPrintSettings;
class nsIWidget;

namespace mozilla::widget {

// The desktop's own dialogs, which sval-window shows over Sval's window, for
// the engine has no display to show one on. Main thread only. Every question
// gets one answer, later, and a dialog the user closes answers with nothing.
class SvalDialog final {
 public:
  struct Files {
    int32_t mMode;  // an nsIFilePicker::Mode
    nsCString mTitle;
    nsCString mAccept;  // the button's label, or empty for the usual one
    nsCString mName;    // the file to save as, or to select
    nsCOMPtr<nsIFile> mFolder;
    nsTArray<nsCString> mFilterNames;
    nsTArray<nsCString> mFilters;  // patterns, with semicolons between
    int32_t mFilter;               // the one chosen at first
  };
  // The addresses chosen, and the filter they were chosen under.
  using FilesChosen = std::function<void(nsTArray<nsCString>&&, int32_t)>;
  static void ChooseFiles(nsIWidget* aParent, const Files& aFiles,
                          FilesChosen&& aDone);

  using ColorChosen = std::function<void(Maybe<nscolor>)>;
  static void ChooseColor(nsIWidget* aParent, const nsAString& aTitle,
                          nscolor aColor, const nsTArray<nscolor>& aPalette,
                          ColorChosen&& aDone);

  // The id of the desktop file of the application chosen.
  using AppChosen = std::function<void(const nsCString&)>;
  static void ChooseApp(nsIWidget* aParent, const nsACString& aTitle,
                        const nsACString& aContentType, AppChosen&& aDone);

  // Fills in aSettings, a Linux print settings object, as the user chooses.
  using PrintChosen = std::function<void(bool)>;
  static void ChoosePrint(nsIWidget* aParent, nsIPrintSettings* aSettings,
                          PrintChosen&& aDone);

  static void Alert(nsIWidget* aParent, const nsAString& aMessage);

  // What sval-window answered to question aId.
  static void OnAnswer(int32_t aId, const nsCString& aData);
};

}  // namespace mozilla::widget

#endif
