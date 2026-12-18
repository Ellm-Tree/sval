/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "Hal.h"
#include "HalLog.h"

#include "mozilla/CocoaProcessPriority.h"
#include "mozilla/StaticPrefs_browser.h"

#include <errno.h>
#include <sys/resource.h>
#include <unistd.h>

// From XNU's bsd/sys/resource_private.h. With PRIO_DARWIN_ROLE, setpriority
// takes a pid and gives that process an application role.
#ifndef PRIO_DARWIN_ROLE
#  define PRIO_DARWIN_ROLE 6
#  define PRIO_DARWIN_ROLE_DEFAULT 0x0
#  define PRIO_DARWIN_ROLE_UI 0x2
#endif

using namespace mozilla::hal;

namespace mozilla::hal_impl {

// macOS runs an application process that has no role at the default quality of
// service at most, whatever class its threads ask for, so a tab's main thread
// competes with a compiler as an equal. The UI role lifts the cap and leaves
// each thread at the class it asked for. The default role puts the cap back;
// the public way to set a role, task_policy_set with TASK_CATEGORY_POLICY,
// refuses to.
void SetProcessPriority(int aPid, ProcessPriority aPriority) {
  HAL_LOG("CocoaProcessPriority - SetProcessPriority(%d, %s)\n", aPid,
          ProcessPriorityToString(aPriority));

  // setpriority takes a pid of 0 as the calling process, whose role is
  // LaunchServices' to set.
  if (aPid <= 0 || aPriority == PROCESS_PRIORITY_PARENT_PROCESS) {
    return;
  }

  const bool raise = StaticPrefs::browser_sval_processPriority_enabled() &&
                     aPriority != PROCESS_PRIORITY_BACKGROUND &&
                     aPriority != PROCESS_PRIORITY_PREALLOC;
  if (setpriority(PRIO_DARWIN_ROLE, aPid,
                  raise ? PRIO_DARWIN_ROLE_UI : PRIO_DARWIN_ROLE_DEFAULT)) {
    HAL_LOG("CocoaProcessPriority - setpriority failed for %d: %d\n", aPid,
            errno);
  }
}

}  // namespace mozilla::hal_impl

namespace mozilla::hal {

void SetOwnProcessPriority(ProcessPriority aPriority) {
  hal_impl::SetProcessPriority(getpid(), aPriority);
}

}  // namespace mozilla::hal
