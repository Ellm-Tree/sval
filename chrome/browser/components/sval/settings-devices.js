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
  const { isPrivateOnly, prefSetting } = window.SvalSettingsHelpers;

  const { htmlElement } = ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalDom.sys.mjs"
  );
  const lazy = {};
  ChromeUtils.defineESModuleGetters(lazy, {
    DEVICE_NAME_PREF:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    DEVICE_NAMES_TOPIC:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    ASKED_PREF: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    DIRECT_PREF: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    DIRECT_TOPIC: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    PLACES_PREF: "moz-src:///browser/components/sval/SvalDirectPlaces.sys.mjs",
    SvalDeviceNames:
      "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
    SvalDirect: "moz-src:///browser/components/sval/SvalDirect.sys.mjs",
    computerName: "moz-src:///browser/components/sval/SvalDeviceNames.sys.mjs",
  });

  /** Sync and devices' category. */
  const CATEGORY = "devices";

  /** Direct sync's switch (direct sync spec §9). */
  const DIRECT_SETTING = "svalDirectSync";

  /** Whether the user has answered whether this device syncs directly. */
  const ASKED_SETTING = "svalDirectAsked";

  /**
   * The offer of direct sync to a device that synced before it came, which
   * no first run or folder choice asked (direct sync spec §9), and its
   * Turn On.
   */
  const OFFER_SETTING = "svalDirectOffer";
  const OFFER_ON_SETTING = "svalDirectOfferOn";

  /** Picking up where the user was reading, under direct sync's switch. */
  const PLACES_SETTING = "svalDirectPlaces";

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

    /** The other devices' rows as drawn, as JSON. */
    _drawnOthers: "[]",

    /** Whether this device syncs, so has devices to sync with directly. */
    _syncs: false,

    /** Has the page ask again whether direct sync's switch shows. */
    _redrawDirect: null,

    /**
     * Shows direct sync's switch while this device has a sync folder and a
     * key, as Add a device… shows.
     *
     * @param {boolean} syncs
     */
    setSyncs(syncs) {
      if (this._syncs !== syncs) {
        this._syncs = syncs;
        this._redrawDirect?.();
      }
    },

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
      for (const topic of [lazy.DEVICE_NAMES_TOPIC, lazy.DIRECT_TOPIC]) {
        lifetime.topic(topic, () => this._describeOtherDevices());
      }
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
     * The devices: this one, then the names the other devices published and
     * which of them are connected directly, or that there are none.
     */
    _describeOtherDevices() {
      const { deviceList, deviceEmpty } = this._els;
      const others = lazy.SvalDeviceNames.otherDevices().map(device => ({
        name: device.name,
        state: lazy.SvalDirect.isConnected(device.id)
          ? "Connected directly"
          : "",
      }));
      // This device's row stays as it is, with what is being typed in it.
      const [mine, ...rows] = deviceList.children;
      if (!mine) {
        deviceList.append(this._thisDeviceRow());
      }
      const drawn = JSON.stringify(others);
      if (this._drawnOthers !== drawn) {
        this._drawnOthers = drawn;
        for (const row of rows) {
          row.remove();
        }
        deviceList.append(
          ...others.map(({ name, state }) =>
            htmlElement(
              document,
              "sval-row",
              { className: "sval-device-row" },
              ui._glyph("laptop"),
              htmlElement(document, "span", { className: "sval-lead" }, name),
              htmlElement(
                document,
                "span",
                { className: "sval-note", slot: "end" },
                state
              )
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
      const { Preferences, SettingGroupManager, SvalSettingsPage } = window;
      prefSetting(DIRECT_SETTING, lazy.DIRECT_PREF, {
        visible: () => this._syncs,
        setup: emitChange => {
          this._redrawDirect = emitChange;
          return () => (this._redrawDirect = null);
        },
        // The switch is an answer too, so the offer goes.
        onUserChange: () => Services.prefs.setBoolPref(lazy.ASKED_PREF, true),
      });
      prefSetting(ASKED_SETTING, lazy.ASKED_PREF);
      Preferences.addSetting({
        id: OFFER_SETTING,
        deps: [DIRECT_SETTING, ASKED_SETTING],
        visible: ({ [DIRECT_SETTING]: direct, [ASKED_SETTING]: asked }) =>
          direct.visible && !direct.value && !asked.value,
        onMessageBarDismiss: () => lazy.SvalDirect.answer(false),
      });
      Preferences.addSetting({
        id: OFFER_ON_SETTING,
        onUserClick: () => lazy.SvalDirect.answer(true),
      });
      // Usable only while direct sync is on, and keeps its value while it is
      // off.
      prefSetting(PLACES_SETTING, lazy.PLACES_PREF, {
        deps: [DIRECT_SETTING],
        disabled: ({ [DIRECT_SETTING]: direct }) => !direct.value,
      });
      SettingGroupManager.registerGroups({
        svalYourDevices: {
          headingLevel: 2,
          icon: "device",
          controlAttrs: {
            label: "Your devices",
            description:
              "These devices are syncing your Workspaces. Your other devices show the name you type for this device.",
            searchkeywords:
              "device name other devices add a device code direct sync network wi-fi tailscale scroll reading place",
          },
          items: [
            SvalSettingsPage.partItem("svalDevicesList", "svalDevicesList"),
            SvalSettingsPage.partItem("svalAddDevice", "svalAddDevice"),
            {
              id: OFFER_SETTING,
              control: "moz-message-bar",
              controlAttrs: {
                dismissable: true,
                description:
                  "Turn on direct sync, and changes to your Workspaces reach your other devices within a few seconds on the same network.",
              },
              items: [
                {
                  id: OFFER_ON_SETTING,
                  control: "sval-button",
                  slot: "actions",
                  controlAttrs: { label: "Turn on" },
                },
              ],
            },
            {
              id: DIRECT_SETTING,
              controlAttrs: {
                label: "Sync directly with your other devices",
                description:
                  "Changes to your Workspaces reach your other devices within a few seconds on the same network, or on a private network like Tailscale. Each device needs direct sync turned on too. Sval keeps syncing through the sync folder.",
              },
              items: [
                {
                  id: PLACES_SETTING,
                  controlAttrs: {
                    label: "Pick up where you left off",
                    description:
                      "When you go to a tab you kept reading on another device, the page scrolls to where you left off.",
                  },
                },
              ],
            },
          ],
        },
      });
    },
  };

  window.SvalDevicesSettings = SvalDevicesSettings;
}
