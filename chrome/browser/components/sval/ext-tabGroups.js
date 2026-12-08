/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* globals EventManager, ExtensionAPIPersistent, ExtensionUtils, windowTracker */

/**
 * The WebExtension `tabGroups` API over Sval's groups, as
 * `SvalExtensionGroups` reads and writes them. `ext-browser.json` loads it
 * in place of Firefox's; Firefox's schema and permission stay as they are.
 *
 * Every ext-*.js script shares one global (`ExtensionCommon`'s
 * `_createExtGlobal`), so everything but `tabGroups` lives in this block.
 */
{
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    SvalExtensionGroups:
      "moz-src:///browser/components/sval/SvalExtensionGroups.sys.mjs",
  });

  const { ExtensionError } = ExtensionUtils;

  /**
   * @param {object} info A group as `SvalExtensionGroups` reports it.
   * @returns {object} The API's `TabGroup`.
   */
  const convert = info => ({
    collapsed: info.collapsed,
    color: info.color,
    id: info.id,
    title: info.title,
    windowId: windowTracker.getId(info.window),
  });

  /**
   * A persistent event fired for each `type` change of a group in a window
   * the extension may see.
   *
   * @param {object} extension
   * @param {string} type
   * @param {Function} fire
   * @param {boolean} [withRemoveInfo] Whether the event carries
   *   `{isWindowClosing}`.
   * @returns {object} The event's registration.
   */
  function listen(extension, type, fire, withRemoveInfo = false) {
    const listener = (changed, info, isWindowClosing) => {
      if (changed !== type || !extension.canAccessWindow(info.window)) {
        return;
      }
      if (withRemoveInfo) {
        fire.async(convert(info), { isWindowClosing });
      } else {
        fire.async(convert(info));
      }
    };
    lazy.SvalExtensionGroups.addListener(listener);
    return {
      unregister() {
        lazy.SvalExtensionGroups.removeListener(listener);
      },
      convert(_fire) {
        fire = _fire;
      },
    };
  }

  this.tabGroups = class extends ExtensionAPIPersistent {
    /**
     * @param {number} groupId
     * @returns {object} The group, with its window, when the extension may
     *   see its window.
     */
    get(groupId) {
      const info = lazy.SvalExtensionGroups.get(groupId);
      if (!this.extension.canAccessWindow(info.window)) {
        throw new ExtensionError(`No group with id: ${groupId}`);
      }
      return info;
    }

    PERSISTENT_EVENTS = {
      onCreated({ fire }) {
        return listen(this.extension, "created", fire);
      },
      onMoved({ fire }) {
        return listen(this.extension, "moved", fire);
      },
      onRemoved({ fire }) {
        return listen(this.extension, "removed", fire, true);
      },
      onUpdated({ fire }) {
        return listen(this.extension, "updated", fire);
      },
    };

    getAPI(context) {
      const extension = this.extension;
      const event = name =>
        new EventManager({
          context,
          module: "tabGroups",
          event: name,
          extensionApi: this,
        }).api();
      return {
        tabGroups: {
          get: groupId => convert(this.get(groupId)),

          move: async (groupId, { index, windowId }) => {
            this.get(groupId);
            const window =
              windowId === null || windowId === undefined
                ? null
                : windowTracker.getWindow(windowId, context);
            return convert(
              await lazy.SvalExtensionGroups.move(groupId, { index, window })
            );
          },

          query: ({ collapsed, color, title, windowId } = {}) => {
            const glob = title != null && new MatchGlob(title);
            const only =
              windowId != null && windowTracker.getWindow(windowId, context);
            return Array.from(windowTracker.browserWindows())
              .filter(
                win => extension.canAccessWindow(win) && (!only || win === only)
              )
              .flatMap(win => lazy.SvalExtensionGroups.groupsOfWindow(win))
              .filter(
                group =>
                  (collapsed == null || group.collapsed === collapsed) &&
                  (color == null || group.color === color) &&
                  (title == null || glob.matches(group.title))
              )
              .map(convert);
          },

          update: async (groupId, changes) => {
            this.get(groupId);
            return convert(
              await lazy.SvalExtensionGroups.update(
                groupId,
                changes,
                extension.id
              )
            );
          },

          onCreated: event("onCreated"),
          onMoved: event("onMoved"),
          onRemoved: event("onRemoved"),
          onUpdated: event("onUpdated"),
        },
      };
    }
  };
}
