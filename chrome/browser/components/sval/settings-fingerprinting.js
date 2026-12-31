/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Privacy and protection's Fingerprinting and Tracking sections,
 * declared as `svalFingerprinting` and `svalTracking`: a setting for each of
 * the settings `SvalFingerprinting` describes, the fingerprinting choice
 * `SvalPrivacySettings` adds, Strict, and Restore with its Undo. Each
 * group's own switches are in the Fingerprinting section's Advanced, under
 * the group's name, since Strict and Restore set them too. The settings are
 * Gecko prefs, so a change made elsewhere redraws them.
 *
 * `settings-page.mjs` loads this as a classic script into Settings.
 */

"use strict";

{
  const { textFrom } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalText.sys.mjs"
  );
  const text = textFrom("sval/settings.ftl");
  const lazy = {};
  // `SvalFingerprinting.sys.mjs` exports functions rather than one object of that
  // name, so it is imported as a namespace.
  ChromeUtils.defineLazyGetter(lazy, "SvalFingerprinting", () =>
    ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFingerprinting.sys.mjs"
    )
  );

  /** What the section shows that is not a pref: the last Restore and its Undo. */
  const view = { msg: "", undo: null };

  /** Set while this page writes the prefs, so their observer can tell. */
  let writing = false;

  /**
   * Runs `write`, which changes fingerprinting prefs on this page's behalf.
   *
   * @param {Function} write
   */
  function fpWrite(write) {
    writing = true;
    try {
      write();
    } finally {
      writing = false;
    }
  }

  /** A change made here or elsewhere supersedes the last Restore's Undo. */
  function fpChanged() {
    view.msg = "";
    view.undo = null;
    drawMessage();
  }

  /** What each setting's `setup` gave, run on any fingerprinting pref. */
  const watchers = new Set();

  const onPref = () => {
    for (const emitChange of [...watchers]) {
      emitChange();
    }
  };

  /**
   * Has `emitChange` run whenever a fingerprinting pref changes, as a
   * setting's `setup` does. Every setting shares one observer per pref,
   * since many settings read the same overrides pref.
   *
   * @param {function(): void} emitChange
   * @returns {function(): void} What stops it.
   */
  function watchPrefs(emitChange) {
    if (!watchers.size) {
      for (const name of lazy.SvalFingerprinting.PREFS) {
        Services.prefs.addObserver(name, onPref);
      }
    }
    watchers.add(emitChange);
    return () => {
      watchers.delete(emitChange);
      if (!watchers.size) {
        for (const name of lazy.SvalFingerprinting.PREFS) {
          Services.prefs.removeObserver(name, onPref);
        }
      }
    };
  }

  /** @param {object} setting From `SvalFingerprinting.GROUPS`. */
  const settingOf = setting => `svalFp-${setting.id}`;

  /**
   * @param {object} config A row's config.
   * @param {string} description
   * @returns {object} The config, with `description` as its line.
   */
  const describedAs = (config, description) => ({
    ...config,
    controlAttrs: { ...config.controlAttrs, description },
  });

  /**
   * Adds the setting for one of `SvalFingerprinting`'s: a switch, or a
   * choice, whose line says what the chosen option does. An advanced
   * switch's line says when it differs from Sval's default.
   *
   * @param {object} setting
   * @param {boolean} item Whether it is one of a group's advanced switches.
   */
  function addFpSetting(setting, item) {
    const fp = lazy.SvalFingerprinting;
    let describe = null;
    if (setting.choices) {
      describe = config =>
        describedAs(
          config,
          setting.choices.find(choice => choice.value === fp.choiceOf(setting))
            ?.note
        );
    } else if (item) {
      describe = config =>
        describedAs(
          config,
          fp.isChanged(setting)
            ? text("settings-fingerprinting-changed", { note: setting.note })
            : setting.note
        );
    }
    window.Preferences.addSetting({
      id: settingOf(setting),
      get: () => (setting.choices ? fp.choiceOf(setting) : fp.isOn(setting)),
      set: value =>
        fpWrite(() =>
          setting.choices
            ? fp.choose(setting, value)
            : fp.setSwitches(new Map([[setting, value]]))
        ),
      onUserChange: fpChanged,
      setup: watchPrefs,
      ...(describe ? { getControlConfig: describe } : {}),
    });
  }

  /**
   * The config of a shown setting's row: a switch, or a select whose line
   * says what the chosen option does.
   *
   * @param {object} setting
   * @param {object} [more] More of the row's config, such as `advanced`.
   * @returns {object}
   */
  function shownItem(setting, more = {}) {
    const controlAttrs = {
      label: setting.label,
      "data-sval-setting": setting.id,
    };
    if (!setting.choices) {
      return {
        id: settingOf(setting),
        controlAttrs: { ...controlAttrs, description: setting.note },
        ...more,
      };
    }
    return {
      id: settingOf(setting),
      control: "sval-select",
      controlAttrs,
      options: setting.choices.map(choice => ({
        value: choice.value,
        controlAttrs: { label: choice.label },
      })),
      ...more,
    };
  }

  /**
   * @param {object[]} items One or two strict settings.
   * @returns {object} Their labels, as the arguments of a message that
   *   names them.
   */
  const namesOf = ([first, second]) =>
    second
      ? { first: first.label, second: second.label }
      : { name: first.label };

  /**
   * @param {object} state `SvalFingerprinting.strictState()`.
   * @returns {string} What Strict's line says.
   */
  function strictText(state) {
    const { on, total, onItems, offItems } = state;
    if (!on) {
      return text("settings-fingerprinting-strict-none", { total });
    }
    if (on === total) {
      return text("settings-fingerprinting-strict-all", { total });
    }
    if (offItems.length <= 2) {
      return text(
        offItems.length === 1
          ? "settings-fingerprinting-strict-some-off-one"
          : "settings-fingerprinting-strict-some-off-two",
        { on, total, ...namesOf(offItems) }
      );
    }
    if (onItems.length <= 2) {
      return text(
        onItems.length === 1
          ? "settings-fingerprinting-strict-some-on-one"
          : "settings-fingerprinting-strict-some-on-two",
        { on, total, ...namesOf(onItems) }
      );
    }
    return text("settings-fingerprinting-strict-some", { on, total });
  }

  /** The section's status line, once the page has drawn it. */
  let message = null;

  /** The Fingerprinting section's Advanced, once the page has drawn it. */
  let advanced = null;

  /**
   * Puts the last Restore and its Undo in the status line, and says on the
   * closed Advanced whether anything in it differs from Sval's defaults.
   */
  function drawMessage() {
    if (!message) {
      return;
    }
    const fp = lazy.SvalFingerprinting;
    window.SvalSettingsUI._say(
      message,
      view.msg,
      view.undo
        ? () => {
            const saved = view.undo;
            fpChanged();
            fpWrite(() => fp.restore(saved));
          }
        : null,
      "fp-undo"
    );
    if (advanced) {
      advanced.note = fp.ITEMS.some(fp.isChanged)
        ? text("settings-fingerprinting-advanced-changed")
        : "";
    }
  }

  window.SvalFingerprintingSettings = {
    register() {
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;
      if (Preferences.getSetting("svalFpStrict")) {
        return;
      }
      const fp = lazy.SvalFingerprinting;
      const groups = fp.GROUPS.filter(group => !group.card);
      const signals = fp.GROUPS.find(group => group.card === "signals");
      for (const group of fp.GROUPS) {
        for (const setting of group.shown) {
          addFpSetting(setting, false);
        }
        for (const setting of group.items) {
          addFpSetting(setting, true);
        }
        Preferences.addSetting({ id: `svalFpGroup-${group.id}` });
      }

      // On while every strict item is on, and mixed while some are; a press
      // turns every one on, or, with every one on, every one off.
      Preferences.addSetting({
        id: "svalFpStrict",
        get: () => {
          const { on, total } = fp.strictState();
          return on === total;
        },
        set: () => {
          const { on, total } = fp.strictState();
          fpWrite(() => fp.setStrict(on !== total));
        },
        onUserChange: fpChanged,
        setup: watchPrefs,
        getControlConfig: config => {
          const state = fp.strictState();
          let checked = "mixed";
          if (!state.on) {
            checked = "false";
          } else if (state.on === state.total) {
            checked = "true";
          }
          return {
            ...config,
            controlAttrs: {
              ...config.controlAttrs,
              description: strictText(state),
              ".mixed": checked === "mixed",
              "data-state": checked,
            },
          };
        },
      });
      // Every fingerprinting setting back to Sval's default, with no
      // confirmation: the status line's Undo puts back what was there.
      Preferences.addSetting({
        id: "svalFpRestore",
        disabled: () => fp.atDefaults(),
        onUserClick: () => {
          view.msg = text("settings-fingerprinting-restored");
          view.undo = fp.snapshot();
          fpWrite(() => fp.restoreDefaults());
          drawMessage();
        },
        setup: watchPrefs,
      });

      SettingGroupManager.registerGroups({
        svalFingerprinting: {
          headingLevel: 2,
          icon: "fingerprinting",
          controlAttrs: {
            label: text("settings-fingerprinting-label"),
            description: text("settings-fingerprinting-description"),
            searchkeywords: text("settings-fingerprinting-keywords"),
          },
          items: [
            {
              id: window.SvalPrivacySettings.FP_WINDOWS,
              control: "sval-select",
              controlAttrs: {
                id: "sval-fp-windows",
                label: text("settings-fingerprinting-windows-label"),
              },
              options: [
                ["all", text("settings-fingerprinting-windows-all")],
                ["private", text("settings-fingerprinting-windows-private")],
                ["off", text("settings-fingerprinting-windows-off")],
              ].map(([value, label]) => ({ value, controlAttrs: { label } })),
            },
            {
              id: "svalFpStrict",
              controlAttrs: {
                id: "sval-fp-strict",
                label: text("settings-fingerprinting-strict-label"),
              },
            },
            {
              id: "svalFpRestore",
              control: "sval-button",
              controlAttrs: {
                id: "sval-fp-restore",
                label: text("settings-fingerprinting-restore"),
              },
            },
            SvalSettingsPage.partItem("svalFpMessage", "svalFpMessage"),
            ...groups.flatMap(group => group.shown.map(s => shownItem(s))),
            ...groups
              .filter(group => group.items.length)
              .map(group => ({
                id: `svalFpGroup-${group.id}`,
                control: "moz-fieldset",
                advanced: true,
                controlAttrs: { label: group.name },
                items: group.items.map(item => ({
                  id: settingOf(item),
                  controlAttrs: {
                    label: item.label,
                    "data-sval-item": item.id,
                  },
                })),
              })),
          ],
        },
        // What Sval tells sites, a group of `SvalFingerprinting`'s, with
        // the rest of Firefox's tracking protection in its Advanced.
        svalTracking: {
          headingLevel: 2,
          icon: "trackers",
          subcategory: "tracking",
          controlAttrs: {
            label: text("settings-tracking-label"),
            searchkeywords: text("settings-tracking-keywords"),
          },
          items: [
            ...signals.shown
              .filter(setting => !setting.advanced)
              .map(setting => shownItem(setting)),
            ...window.SvalPrivacySettings.trackingItems,
            ...signals.shown
              .filter(setting => setting.advanced)
              .map(setting => shownItem(setting, { advanced: true })),
          ],
        },
      });
    },

    /** @param {SvalScope} scope Ends as the page goes. */
    init(scope) {
      message = document.getElementById("sval-fp-message");
      advanced = document.querySelector(
        'sval-settings-section[group-id="svalFingerprinting"] > section > sval-advanced'
      );
      // The prefs settings sync and about:config can move while the page is
      // on screen. A change from elsewhere makes the last Restore's Undo
      // stale.
      for (const name of lazy.SvalFingerprinting.PREFS) {
        scope.pref(name, () => {
          if (!writing) {
            fpChanged();
          }
          drawMessage();
        });
      }
      scope.add(() => {
        message = null;
        advanced = null;
      });
      drawMessage();
    },
  };
}
