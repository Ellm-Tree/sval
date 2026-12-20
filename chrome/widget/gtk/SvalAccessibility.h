/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#ifndef SvalAccessibility_h_
#define SvalAccessibility_h_

typedef struct _AtkObject AtkObject;
class nsIWidget;

namespace mozilla::widget {

// Screen readers know a hosted Sval by sval-window, whose windows they read
// down to what the engine drew. Each window's accessible tree hangs there
// from a plug of the engine's that a socket of GTK's holds. Main thread only.
class SvalAccessibility final {
 public:
  // What the engine gives the accessibility bus in place of an application.
  // A plug keeps Sval from being listed there twice.
  static AtkObject* Application();

  static void Embed(nsIWidget* aWindow, AtkObject* aRoot);
  static void Remove(AtkObject* aRoot);

  // The bus is there. Gecko makes the trees of open windows before it is.
  static void OnBus();
};

}  // namespace mozilla::widget

#endif
