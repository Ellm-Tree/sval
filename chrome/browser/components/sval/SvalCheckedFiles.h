/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef mozilla_sval_SvalCheckedFiles_h
#define mozilla_sval_SvalCheckedFiles_h

#include "nsISvalCheckedFiles.h"

namespace mozilla::sval {

class CheckedFiles final : public nsISvalCheckedFiles {
 public:
  NS_DECL_ISUPPORTS
  NS_DECL_NSISVALCHECKEDFILES

 private:
  ~CheckedFiles() = default;
};

}  // namespace mozilla::sval

#endif  // mozilla_sval_SvalCheckedFiles_h
