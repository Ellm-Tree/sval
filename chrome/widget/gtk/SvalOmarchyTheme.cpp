/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalOmarchyTheme.h"

#include <gio/gio.h>

#include "mozilla/GRefPtr.h"
#include "mozilla/GUniquePtr.h"
#include "mozilla/Services.h"
#include "nsIObserverService.h"

namespace mozilla::widget {

void WatchOmarchyTheme() {
  static GFileMonitor* sMonitor;
  // Omarchy keeps its state under $HOME whatever XDG_STATE_HOME says.
  const GUniquePtr<gchar> folder(g_build_filename(
      g_get_home_dir(), ".local", "state", "omarchy", nullptr));
  if (sMonitor || !g_file_test(folder.get(), G_FILE_TEST_IS_DIR)) {
    return;
  }
  // Omarchy writes it once a theme switch has put the new colors in place.
  const GUniquePtr<gchar> path(
      g_build_filename(folder.get(), "current", "theme.name", nullptr));
  const RefPtr<GFile> file = dont_AddRef(g_file_new_for_path(path.get()));
  sMonitor = g_file_monitor_file(file, G_FILE_MONITOR_NONE, nullptr, nullptr);
  if (!sMonitor) {
    return;
  }
  g_signal_connect(
      sMonitor, "changed",
      G_CALLBACK(+[](GFileMonitor*, GFile*, GFile*, GFileMonitorEvent aEvent,
                     gpointer) {
        nsCOMPtr<nsIObserverService> observers = services::GetObserverService();
        if (aEvent == G_FILE_MONITOR_EVENT_CHANGES_DONE_HINT && observers) {
          observers->NotifyObservers(nullptr, "sval-desktop-colors-changed",
                                     nullptr);
        }
      }),
      nullptr);
}

}  // namespace mozilla::widget
