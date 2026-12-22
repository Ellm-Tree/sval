/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The Sync and devices category's Devices section, as
 * `SvalDevicesSettings`: this device's name and the other devices'. It
 * also shows the parts of the category an address names, and turns the
 * category's controls off while every window is private.
 *
 * `settings-page.mjs` loads this as a classic script into Settings, after
 * the Sync card's and Add a device's scripts, whose parts it shows.
 */

"use strict";

{
  const ui = window.SvalSettingsUI;
  const { isPrivateOnly } = window.SvalSettingsHelpers;

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    DEVICE_NAME_PREF:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    DEVICE_NAMES_TOPIC:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    SvalDeviceNames:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    computerName: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  });

  /** Sync and devices' category. */
  const CATEGORY = "devices";

  /** The parts of the category an address names. */
  const PARTS = new Set([
    "storage",
    "offer",
    "claim",
    "change",
    "choose",
    "top",
  ]);

  const SvalDevicesSettings = {
    /** The Devices section's elements, found by `init`. */
    _els: null,

    /**
     * Finds and wires the other devices' names, and shows the parts of the
     * category an address names.
     *
     * @param {SvalScope} lifetime Ends as the page goes.
     */
    init(lifetime) {
      const byId = id => document.getElementById(id);
      this._els = {
        heading: byId(`sval-pane-${CATEGORY}-title`),
        deviceList: byId("sval-device-list"),
        deviceEmpty: byId("sval-device-empty"),
      };
      lifetime.topic(lazy.DEVICE_NAMES_TOPIC, () =>
        this._describeOtherDevices()
      );
      this._describeOtherDevices();
      if (isPrivateOnly()) {
        this._showPrivateOnly();
      }
      window.SvalSettingsPage.registerParts(CATEGORY, {
        show: part => this._showPart(part),
      });
    },

    /**
     * Turns off every control of Sync and devices, its dialogs' included:
     * storage, syncing, pairing and the device's name have nothing to act
     * on. The Sync card's state says why (`SvalPanelModel.syncPage`).
     */
    _showPrivateOnly() {
      const controls =
        "button, input, sval-button, sval-field, sval-switch, sval-select, sval-choice";
      const storage = window.SvalStorageSettings._els;
      // Disabled rather than `inert`, which would hide the card's state from
      // a screen reader too.
      for (const control of [
        ...(document
          .getElementById(`sval-pane-${CATEGORY}`)
          ?.querySelectorAll(controls) ?? []),
        ...[
          storage.locationDialog,
          storage.dropboxDialog,
          storage.serverDialog,
        ].flatMap(dialog => [...dialog.querySelectorAll(controls)]),
      ]) {
        control.disabled = true;
      }
    },

    /**
     * Shows the part of Sync and devices an address names: `"offer"`,
     * `"claim"` or `"storage"` put the caret on the device flow, the code
     * field or the folder's way forward; `"change"` and `"choose"` run the
     * Sync card's Change… and Choose folder…; `"top"` or nothing lands on
     * the category's title, which the page does itself.
     *
     * @param {?string} part
     */
    _showPart(part) {
      const storage = window.SvalStorageSettings;
      const page = storage._page;
      if (part === "offer" && page?.addDevice) {
        window.SvalPairingSettings._els.pairingOpen.focus();
      } else if (part === "claim" && page?.primary?.command === "enterCode") {
        storage.runSyncCommand("enterCode");
      } else if (part === "change" && page?.location) {
        // The footer's Change… and Choose another folder… do what the Sync
        // card's do, in every state with a folder chosen.
        storage.runSyncCommand("changeLocation");
      } else if (
        part === "choose" &&
        page?.primary?.command === "chooseInUse"
      ) {
        storage.runSyncCommand("chooseInUse");
      } else if (part && part !== "top") {
        // The state's own way forward, else the folder's.
        const els = storage._els;
        (
          els.syncButtons.querySelector("sval-button") ??
          (els.storageChange.hidden ? els.storageChoose : els.storageChange)
        ).focus();
      } else if (part === "top") {
        this._els.heading.focus();
      }
    },

    /**
     * Shows the part of Sync and devices `which` names, with the caret
     * there. The panel calls this on a settings tab that is already open.
     *
     * @param {string} [which] `"claim"`, `"offer"`, `"storage"`, or anything
     *   else, or nothing, for the category's title.
     */
    focusSection(which) {
      const part = PARTS.has(which) ? which : "top";
      window.SvalSettingsPage.go(`${CATEGORY}-${part}`);
    },

    /**
     * This device's row, the first in the list of devices: its name in a
     * field, which the other devices list it by. A name equal to the
     * computer's is stored as none, so it follows the computer's if that
     * changes.
     *
     * @returns {Element}
     */
    _thisDeviceRow() {
      const shown = () =>
        Services.prefs.getStringPref(lazy.DEVICE_NAME_PREF, "") ||
        lazy.computerName();
      const field = htmlElement(document, "sval-field", {
        id: "sval-device-name",
        className: "sval-device-name",
        value: shown(),
        placeholder: lazy.computerName(),
        disabled: isPrivateOnly(),
        attrs: {
          maxlength: "64",
          spellcheck: "false",
          autocomplete: "off",
          "aria-label": "This device's name",
          "aria-describedby": "sval-device-this",
        },
      });
      field.addEventListener("change", () => {
        const name = field.value.replace(/\s+/g, " ").trim();
        Services.prefs.setStringPref(
          lazy.DEVICE_NAME_PREF,
          name === lazy.computerName() ? "" : name
        );
        field.value = shown();
      });
      return htmlElement(
        document,
        "sval-row",
        { className: "sval-device-row", dataset: { device: "this" } },
        ui._glyph("laptop"),
        field,
        htmlElement(
          document,
          "span",
          { className: "sval-note", id: "sval-device-this", slot: "end" },
          "This device"
        )
      );
    },

    /**
     * The devices: this one, then the names the other devices published,
     * or that there are none.
     */
    _describeOtherDevices() {
      const { deviceList, deviceEmpty } = this._els;
      const others = lazy.SvalDeviceNames.others();
      // This device's row stays as it is, with what is being typed in it.
      const [mine, ...rows] = deviceList.children;
      if (!mine) {
        deviceList.append(this._thisDeviceRow());
      }
      const shown = rows.map(row => row.textContent);
      if (shown.join("\n") !== others.join("\n")) {
        for (const row of rows) {
          row.remove();
        }
        deviceList.append(
          ...others.map(name =>
            htmlElement(
              document,
              "sval-row",
              { className: "sval-device-row" },
              ui._glyph("laptop"),
              htmlElement(document, "span", { className: "sval-lead" }, name)
            )
          )
        );
      }
      ui._setText(
        deviceEmpty,
        others.length ? "" : "No other device is syncing with this device yet."
      );
    },

    /**
     * Declares the Devices section: the list of devices and Add a device's
     * flow, both Sval's own parts.
     */
    register() {
      const { SettingGroupManager, SvalSettingsPage } = window;
      SettingGroupManager.registerGroups({
        svalYourDevices: {
          headingLevel: 2,
          icon: "device",
          controlAttrs: {
            label: "Your devices",
            description:
              "These devices are syncing your Workspaces. Your other devices show the name you type for this device.",
            searchkeywords: "device name other devices add a device code",
          },
          items: [
            SvalSettingsPage.partItem("svalDevicesList", "svalDevicesList"),
            SvalSettingsPage.partItem("svalAddDevice", "svalAddDevice"),
          ],
        },
      });
    },
  };

  window.SvalDevicesSettings = SvalDevicesSettings;
}
