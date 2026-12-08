/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */
/* import-globals-from sval_preferences_helpers.js */

/**
 * A section of Settings drawn from a config (`sval-settings-section`) draws
 * Sval's form elements as its controls: each shows its setting's value, and
 * a user's change reaches the setting through the element's `change`, with
 * the label and description the config gives drawn by the setting's row and
 * naming its control. A setting changed elsewhere shows in the element, and
 * a locked one disables it.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_preferences_helpers.js",
  this
);

const GROUP_ID = "svalProbeFormControls";

/**
 * A settings page with a group of one switch, one select and one number
 * field, each on a setting held in `store`, and the group's elements.
 *
 * @returns {Promise<object>}
 */
async function groupOfControls() {
  const ui = await openSettings();
  await ui.view.show("sync");
  const { Preferences } = ui.page;
  const store = {
    on: false,
    when: "900",
    rate: "4",
    side: "left",
    locked: false,
  };
  for (const [id, key] of [
    ["svalProbeSwitch", "on"],
    ["svalProbeSelect", "when"],
    ["svalProbeField", "rate"],
    ["svalProbeChoice", "side"],
  ]) {
    Preferences.addSetting({
      id,
      get: () => store[key],
      set: value => {
        store[key] = value;
      },
      disabled: () => store.locked,
    });
  }
  const doc = ui.page.document;
  const group = doc.createElement("sval-settings-section");
  group.groupId = GROUP_ID;
  group.getSetting = Preferences.getSetting.bind(Preferences);
  group.config = {
    controlAttrs: { label: "Probe" },
    items: [
      {
        id: "svalProbeSwitch",
        control: "sval-switch",
        controlAttrs: {
          label: "Show the probe",
          description: "It shows in every window.",
        },
      },
      {
        id: "svalProbeSelect",
        control: "sval-select",
        controlAttrs: { label: "Wait" },
        options: [
          { value: "300", control: "option", controlAttrs: { label: "5" } },
          { value: "900", control: "option", controlAttrs: { label: "15" } },
        ],
      },
      {
        id: "svalProbeField",
        control: "sval-field",
        controlAttrs: { label: "Rate", type: "number" },
      },
      {
        id: "svalProbeChoice",
        control: "sval-choice",
        controlAttrs: { label: "Side", look: "segments" },
        options: [
          { value: "left", controlAttrs: { label: "Left" } },
          {
            value: "right",
            controlAttrs: { label: "Right", description: "Beside the page" },
          },
        ],
      },
    ],
  };
  ui.view.paneElement("sync").prepend(group);
  atTaskEnd(() => group.remove());
  await within(group.updateComplete, 5_000, "the group drawing");
  group.scrollIntoView();
  const controls = [...group.querySelectorAll("sval-setting")];
  for (const control of controls) {
    await within(control.updateComplete, 5_000, "a control drawing");
  }
  const [toggle, select, field] = [
    "sval-switch",
    "sval-select",
    "sval-field",
  ].map(tag => group.querySelector(tag));
  for (const el of [toggle, select, field]) {
    await fieldDrawn(el);
  }
  const choice = group.querySelector("sval-choice");
  await choiceDrawn(choice);
  return { ui, store, group, toggle, select, field, choice, Preferences };
}

/**
 * @param {Element} control
 * @returns {Element} The label its setting's row draws.
 */
function rowLabel(control) {
  return control.closest("sval-setting").querySelector(".sval-setting-label");
}

add_task(async function a_choice_is_a_sections_radio_group() {
  const { store, choice, Preferences } = await groupOfControls();
  Assert.deepEqual(
    choice.options.map(option => option.localName),
    ["sval-choice-option", "sval-choice-option"],
    "the config's options are the choice's options"
  );
  Assert.equal(choice.value, "left", "the choice shows its setting");
  Assert.ok(choiceRadio(choiceOption(choice, "left")).checked);
  Assert.ok(!("checked" in choice), "with no checked of its own");

  await pickChoice(choice, "right");
  Assert.equal(store.side, "right", "a click sets the setting");
  choice.focus();
  EventUtils.synthesizeKey("KEY_ArrowLeft", {}, choice.documentGlobal);
  Assert.equal(store.side, "left", "and so does an arrow key");

  const group = await accessibleOf(fieldInner(choice));
  Assert.equal(group.name, "Side", "the config's label names the group");
  const right = await accessibleOf(choiceRadio(choiceOption(choice, "right")));
  Assert.equal(right.name, "Right", "an option's label names its radio");
  Assert.equal(right.description, "Beside the page", "and describes it");

  store.side = "right";
  store.locked = true;
  Preferences.getSetting("svalProbeChoice").onChange();
  await TestUtils.waitForCondition(
    () =>
      choice.options.every(option => choiceRadio(option).disabled) &&
      choiceRadio(choiceOption(choice, "right")).checked,
    "the choice follows and locks with its setting"
  );
});

add_task(async function a_users_change_reaches_its_setting() {
  const { store, toggle, select, field } = await groupOfControls();

  Assert.ok(!toggle.checked, "the switch shows its setting");
  Assert.equal(select.value, "900", "the select shows its setting");
  Assert.equal(field.value, "4", "the field shows its setting");

  EventUtils.synthesizeMouseAtCenter(
    fieldInner(toggle),
    {},
    toggle.documentGlobal
  );
  Assert.strictEqual(store.on, true, "a click on the switch sets its setting");

  await pickOption(select, "300");
  Assert.equal(store.when, "300", "a pick sets the select's setting");

  await typeInto(field, "12");
  Assert.equal(store.rate, "4", "typing alone sets nothing yet");
  EventUtils.synthesizeKey("KEY_Enter", {}, field.documentGlobal);
  Assert.equal(store.rate, "12", "and the committed value sets the setting");
});

add_task(async function the_config_labels_and_describes_its_control() {
  const { toggle, select, field } = await groupOfControls();
  for (const [el, name] of [
    [toggle, "Show the probe"],
    [select, "Wait"],
    [field, "Rate"],
  ]) {
    const label = rowLabel(el);
    Assert.ok(label.checkVisibility(), `${el.localName}'s row draws its label`);
    const acc = await accessibleOf(fieldInner(el));
    Assert.equal(acc.name, name, "which names its control");
  }
  const acc = await accessibleOf(fieldInner(toggle));
  Assert.equal(
    acc.description,
    "It shows in every window.",
    "the description describes it"
  );
  const page = toggle.documentGlobal;
  EventUtils.synthesizeMouseAtCenter(rowLabel(toggle), {}, page);
  Assert.ok(toggle.checked, "a click on the drawn label toggles the switch");
});

add_task(async function a_setting_changed_elsewhere_shows_and_locks() {
  const { store, toggle, select, field, Preferences } = await groupOfControls();
  store.on = true;
  store.when = "300";
  store.rate = "9";
  store.locked = true;
  for (const id of ["svalProbeSwitch", "svalProbeSelect", "svalProbeField"]) {
    Preferences.getSetting(id).onChange();
  }
  for (const el of [toggle, select, field]) {
    await TestUtils.waitForCondition(
      () => fieldInner(el).disabled,
      `${el.localName} locks with its setting`
    );
  }
  Assert.ok(toggle.checked && fieldInner(toggle).checked, "the switch follows");
  Assert.equal(select.value, "300", "the select follows");
  Assert.equal(
    fieldInner(select).querySelector(".label").textContent,
    select.choices.find(([value]) => value === "300")[1],
    "and draws its choice"
  );
  Assert.equal(fieldInner(field).value, "9", "the field follows");
});
