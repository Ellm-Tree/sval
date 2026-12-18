/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef mozilla_CocoaProcessPriority_h
#define mozilla_CocoaProcessPriority_h

#include "mozilla/HalTypes.h"

namespace mozilla::hal {

/**
 * Gives the calling child process the role `aPriority` asks for, as
 * hal::SetProcessPriority gives another process one from the parent.
 *
 * LaunchServices gives a child the UI role when it takes its name in
 * ipc::SetThisProcessName, after the parent has set the role it launched with.
 * A content process that is not in front sets its own again after that.
 */
void SetOwnProcessPriority(ProcessPriority aPriority);

}  // namespace mozilla::hal

#endif  // mozilla_CocoaProcessPriority_h
