/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalOmarchyTheme_h_
#define SvalOmarchyTheme_h_

namespace mozilla::widget {

// Notifies sval-desktop-colors-changed whenever Omarchy switches its theme, on
// a system that has Omarchy. Parent process, main thread.
void WatchOmarchyTheme();

}  // namespace mozilla::widget

#endif
