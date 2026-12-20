/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

#include "SvalAccessibility.h"

#include <atk/atk.h>
#include <dlfcn.h>

#include <map>

#include "HeadlessWidget.h"
#include "SvalWindowHost.h"

namespace mozilla::widget {

struct Plug {
  AtkObject* mPlug;
  uint32_t mView;
};

static std::map<AtkObject*, Plug>& Plugs() {
  static std::map<AtkObject*, Plug> plugs;
  return plugs;
}

static void SetChild(AtkObject* aPlug, AtkObject* aChild) {
  // Newer than the ATK Sval builds against.
  static auto setChild = reinterpret_cast<void (*)(AtkPlug*, AtkObject*)>(
      dlsym(RTLD_DEFAULT, "atk_plug_set_child"));
  if (setChild) {
    setChild(ATK_PLUG(aPlug), aChild);
  }
}

static void SendPlace(const Plug& aPlug) {
  // Null until the accessibility bus is there (OnBus).
  if (gchar* id = atk_plug_get_id(ATK_PLUG(aPlug.mPlug))) {
    Msg msg = {.type = MSG_ACCESSIBLE, .view = aPlug.mView};
    g_strlcpy(msg.text, id, sizeof(msg.text));
    g_free(id);
    SvalWindowHost::Send(msg);
  }
}

AtkObject* SvalAccessibility::Application() {
  static AtkObject* plug = atk_plug_new();
  return plug;
}

void SvalAccessibility::Embed(nsIWidget* aWindow, AtkObject* aRoot) {
  nsIWidget* window = aWindow ? aWindow->GetTopLevelWidget() : nullptr;
  if (!window || !aRoot) {
    return;
  }
  Remove(aRoot);
  AtkObject* plug = atk_plug_new();
  SetChild(plug, aRoot);
  // Every widget of a hosted Sval's main process is a HeadlessWidget.
  Plugs()[aRoot] = {plug, static_cast<HeadlessWidget*>(window)->SvalView()};
  SendPlace(Plugs()[aRoot]);
}

void SvalAccessibility::OnBus() {
  for (const auto& [root, plug] : Plugs()) {
    SendPlace(plug);
  }
}

void SvalAccessibility::Remove(AtkObject* aRoot) {
  auto plug = Plugs().extract(aRoot);
  if (!plug.empty()) {
    SetChild(plug.mapped().mPlug, nullptr);
    g_object_unref(plug.mapped().mPlug);
  }
}

}  // namespace mozilla::widget
