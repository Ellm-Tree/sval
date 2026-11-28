/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * `sval-choice` (`elements/sval-choice.mjs`) behaves as a group of native
 * radios: a click on an option chooses it and fires `input` then `change`
 * from the group; the arrow keys move the choice and check each option as
 * they pass it, around the ends and past disabled and hidden options; the
 * group keeps one Tab stop, on its chosen option; `value` set from code
 * fires nothing; a disabled group or fieldset takes no pick; its form reads,
 * resets and validates it. Assistive technology reads a radio group of
 * radios, each named by its option's label and described by its
 * description. The browser window registers it (`SvalWindow.mount`).
 */

const HTML_NS = "http://www.w3.org/1999/xhtml";

/**
 * A box over the window's content holding `children`, removed when the task
 * ends.
 *
 * @param {...Node} children
 * @returns {Element}
 */
function stage(...children) {
  const box = document.createElementNS(HTML_NS, "div");
  box.style.cssText =
    "position: fixed; inset-block-start: 120px; inset-inline-start: 120px; z-index: 2147483647; display: flex; flex-direction: column; gap: 8px; padding: 8px; width: 480px";
  box.append(...children);
  document.documentElement.append(box);
  atTaskEnd(() => box.remove());
  return box;
}

/**
 * @param {string} tag
 * @param {object} [attrs]
 * @param {...Node|string} children
 * @returns {Element}
 */
function make(tag, attrs = {}, ...children) {
  const el = document.createElementNS(HTML_NS, tag);
  for (const [name, value] of Object.entries(attrs)) {
    el.setAttribute(name, value);
  }
  el.append(...children);
  return el;
}

/**
 * A choice of `values`, each option labelled by its value in capitals.
 *
 * @param {object} attrs The group's attributes.
 * @param {string[]} values
 * @returns {Element}
 */
function choiceOf(attrs, values) {
  return make(
    "sval-choice",
    attrs,
    ...values.map(value =>
      make("sval-choice-option", { value }, value.toUpperCase())
    )
  );
}

/**
 * The `input` and `change` events `el` hears, in order.
 *
 * @param {Element} el
 * @returns {string[]}
 */
function eventsOf(el) {
  const seen = [];
  for (const type of ["input", "change"]) {
    el.addEventListener(type, event => {
      Assert.equal(event.target, el, `${type} comes from the group`);
      seen.push(type);
    });
  }
  return seen;
}

/**
 * Whether the accessible of `option`'s radio reads as checked.
 *
 * @param {Element} option
 * @returns {Promise<boolean>}
 */
async function readsChecked(option) {
  const acc = await accessibleOf(choiceRadio(option));
  const state = {};
  acc.getState(state, {});
  return !!(state.value & Ci.nsIAccessibleStates.STATE_CHECKED);
}

/** @returns {Element} The option the focus is on, or null. */
function focusedOption() {
  const active = document.activeElement;
  return active?.localName === "sval-choice-option" ? active : null;
}

add_task(async function a_click_chooses_and_fires_from_the_group() {
  const choice = choiceOf({ "aria-label": "Side" }, ["left", "right"]);
  stage(choice);
  await choiceDrawn(choice);
  Assert.ok(customElements.get("sval-choice"), "the window registers it");
  Assert.ok(!("checked" in choice), "the group exposes no checked");
  Assert.equal(choice.value, "", "nothing is chosen to begin with");
  const seen = eventsOf(choice);

  await pickChoice(choice, "right");
  Assert.equal(choice.value, "right", "a click chooses the option");
  Assert.deepEqual(seen, ["input", "change"], "firing input, then change");
  Assert.ok(choiceOption(choice, "right").checked, "the option is checked");
  Assert.ok(await readsChecked(choiceOption(choice, "right")));
  Assert.ok(!(await readsChecked(choiceOption(choice, "left"))));

  seen.length = 0;
  await pickChoice(choice, "right");
  Assert.deepEqual(seen, [], "a click on the chosen option fires nothing");

  await pickChoice(choice, "left");
  Assert.equal(choice.value, "left");
  Assert.ok(!choiceOption(choice, "right").checked, "the other unchecks");
  Assert.ok(!choiceRadio(choiceOption(choice, "right")).checked);
  Assert.deepEqual(seen, ["input", "change"]);

  seen.length = 0;
  choiceOption(choice, "right").click();
  Assert.equal(choice.value, "right", "an option's click() chooses it");
  Assert.deepEqual(seen, ["input", "change"]);
});

add_task(async function value_from_code_fires_nothing() {
  const choice = choiceOf({ "aria-label": "Level", value: "b" }, [
    "a",
    "b",
    "c",
  ]);
  stage(choice);
  await choiceDrawn(choice);
  Assert.equal(choice.value, "b", "the value attribute is the first choice");
  Assert.ok(choiceRadio(choiceOption(choice, "b")).checked);
  const seen = eventsOf(choice);

  choice.value = "c";
  Assert.ok(
    choiceOption(choice, "c").checked,
    "a value set from code shows at once"
  );
  await choiceDrawn(choice);
  Assert.ok(choiceRadio(choiceOption(choice, "c")).checked);
  Assert.ok(!choiceRadio(choiceOption(choice, "b")).checked);

  choice.value = "none";
  await choiceDrawn(choice);
  Assert.equal(choice.selectedOption, null, "an unknown value chooses none");
  Assert.ok(
    choice.options.every(option => !choiceRadio(option).checked),
    "and checks no radio"
  );
  Assert.deepEqual(seen, [], "none of it fires");

  const seeded = make(
    "sval-choice",
    { "aria-label": "Seeded" },
    make("sval-choice-option", { value: "x" }, "X"),
    make("sval-choice-option", { value: "y", checked: "" }, "Y")
  );
  stage(seeded);
  await choiceDrawn(seeded);
  Assert.equal(seeded.value, "y", "an option's checked attribute chooses it");
});

add_task(async function arrows_move_and_check_as_native_radios() {
  const choice = choiceOf({ "aria-label": "Engine", value: "a" }, [
    "a",
    "b",
    "c",
    "d",
  ]);
  stage(choice);
  await choiceDrawn(choice);
  choiceOption(choice, "c").disabled = true;
  await choiceDrawn(choice);
  const seen = eventsOf(choice);

  choice.focus();
  Assert.equal(focusedOption(), choiceOption(choice, "a"), "focus() reaches a");
  EventUtils.synthesizeKey("KEY_ArrowRight");
  Assert.equal(choice.value, "b", "Right chooses the next option");
  Assert.equal(focusedOption(), choiceOption(choice, "b"), "and focuses it");
  Assert.deepEqual(seen, ["input", "change"], "firing as a click does");

  EventUtils.synthesizeKey("KEY_ArrowDown");
  Assert.equal(choice.value, "d", "Down passes over a disabled option");
  EventUtils.synthesizeKey("KEY_ArrowRight");
  Assert.equal(choice.value, "a", "and the last wraps to the first");
  EventUtils.synthesizeKey("KEY_ArrowLeft");
  Assert.equal(choice.value, "d", "Left wraps back to the last");
  EventUtils.synthesizeKey("KEY_ArrowUp");
  Assert.equal(choice.value, "b", "Up moves back, past the disabled one");

  choiceOption(choice, "a").hidden = true;
  await choiceDrawn(choice);
  EventUtils.synthesizeKey("KEY_ArrowUp");
  Assert.equal(choice.value, "d", "a hidden option is passed over too");
  Assert.equal(
    seen.length,
    12,
    "each move fires input and change once: " + seen
  );
});

add_task(async function arrows_follow_a_right_to_left_page() {
  const choice = choiceOf({ "aria-label": "Side", value: "a", dir: "rtl" }, [
    "a",
    "b",
    "c",
  ]);
  stage(choice);
  await choiceDrawn(choice);
  choice.focus();
  EventUtils.synthesizeKey("KEY_ArrowLeft");
  Assert.equal(choice.value, "b", "Left moves forward right to left");
  EventUtils.synthesizeKey("KEY_ArrowRight");
  Assert.equal(choice.value, "a", "and Right back");
});

add_task(async function the_group_keeps_one_tab_stop() {
  const before = make("button", {}, "Before");
  const choice = choiceOf({ "aria-label": "Side", value: "b" }, [
    "a",
    "b",
    "c",
  ]);
  const after = make("button", {}, "After");
  stage(before, choice, after);
  await choiceDrawn(choice);
  before.focus();
  EventUtils.synthesizeKey("KEY_Tab");
  Assert.equal(focusedOption(), choiceOption(choice, "b"), "Tab enters on b");
  EventUtils.synthesizeKey("KEY_Tab");
  Assert.equal(document.activeElement, after, "and the next Tab leaves");
  EventUtils.synthesizeKey("KEY_Tab", { shiftKey: true });
  Assert.equal(
    focusedOption(),
    choiceOption(choice, "b"),
    "Shift+Tab comes back to the chosen option"
  );

  choice.value = "none";
  await choiceDrawn(choice);
  before.focus();
  EventUtils.synthesizeKey("KEY_Tab");
  Assert.equal(
    focusedOption(),
    choiceOption(choice, "a"),
    "with nothing chosen, Tab enters on the first option"
  );
  Assert.equal(choice.value, "none", "and chooses nothing");
  EventUtils.synthesizeKey(" ");
  Assert.equal(choice.value, "a", "Space chooses it");
});

add_task(async function a_disabled_group_takes_no_pick() {
  const choice = choiceOf({ "aria-label": "Off", value: "a", disabled: "" }, [
    "a",
    "b",
  ]);
  const fieldset = make(
    "fieldset",
    { disabled: "" },
    make("legend", {}, "Level"),
    choiceOf({ "aria-label": "In a fieldset", value: "a" }, ["a", "b"])
  );
  stage(choice, fieldset);
  const inFieldset = fieldset.querySelector("sval-choice");
  await choiceDrawn(choice);
  await choiceDrawn(inFieldset);
  const seen = eventsOf(choice);
  for (const group of [choice, inFieldset]) {
    Assert.ok(
      group.options.every(option => choiceRadio(option).disabled),
      `${group.ariaLabel}: every radio is disabled`
    );
  }
  AccessibilityUtils.setEnv({
    mustBeEnabled: false,
    focusableRule: false,
    mustHaveAccessibleRule: false,
  });
  EventUtils.synthesizeMouseAtCenter(
    choiceRadio(choiceOption(choice, "b")),
    {}
  );
  AccessibilityUtils.resetEnv();
  Assert.equal(choice.value, "a", "a click chooses nothing");
  Assert.deepEqual(seen, [], "nor fires");

  fieldset.disabled = false;
  await within(
    TestUtils.waitForCondition(
      () => !choiceRadio(choiceOption(inFieldset, "b")).disabled,
      "the fieldset's radios turn on"
    ),
    5_000,
    "the fieldset enabling its choice"
  );
  await pickChoice(inFieldset, "b");
  Assert.equal(inFieldset.value, "b", "an enabled fieldset lets it choose");

  choice.disabled = false;
  await choiceDrawn(choice);
  await pickChoice(choice, "b");
  Assert.equal(choice.value, "b", "turned on, the group chooses");
});

add_task(async function its_form_reads_resets_and_validates_it() {
  const choice = choiceOf({ name: "side", value: "left", "aria-label": "S" }, [
    "left",
    "right",
  ]);
  const needed = choiceOf({ name: "level", required: "", "aria-label": "L" }, [
    "low",
    "high",
  ]);
  const form = make("form", {}, choice, needed);
  stage(form);
  await choiceDrawn(choice);
  await choiceDrawn(needed);
  Assert.equal(choice.form, form, "its form owns it");
  Assert.equal(new FormData(form).get("side"), "left", "the form reads it");
  Assert.ok(!needed.checkValidity(), "required with nothing chosen is invalid");
  Assert.ok(needed.validity.valueMissing, "for a missing value");
  Assert.ok(!form.checkValidity(), "which holds the form back");

  await pickChoice(choice, "right");
  await pickChoice(needed, "high");
  Assert.equal(new FormData(form).get("side"), "right");
  Assert.equal(new FormData(form).get("level"), "high");
  Assert.ok(form.checkValidity(), "a choice makes it valid");

  form.reset();
  await choiceDrawn(choice);
  await choiceDrawn(needed);
  Assert.equal(choice.value, "left", "a reset goes back to the attribute");
  Assert.equal(needed.value, "", "or to nothing");
  Assert.ok(choiceRadio(choiceOption(choice, "left")).checked);
});

add_task(async function assistive_technology_reads_a_radio_group() {
  const heading = make("h3", { id: "probe-choice-heading" }, "Toolbar");
  const choice = make(
    "sval-choice",
    { "aria-labelledby": "probe-choice-heading", look: "cards", value: "a" },
    make(
      "sval-choice-option",
      { value: "a" },
      "Above the page",
      make("span", { slot: "description" }, "A row across the top.")
    ),
    make("sval-choice-option", {
      value: "b",
      label: "In the panel",
      description: "At the top of the panel.",
    }),
    make("sval-choice-option", { value: "c" }, "Plain")
  );
  const drawnLabel = choiceOf({ label: "Media", description: "On sites" }, [
    "on",
    "off",
  ]);
  stage(heading, choice, drawnLabel);
  await choiceDrawn(choice);
  await choiceDrawn(drawnLabel);

  const group = await accessibleOf(fieldInner(choice));
  Assert.equal(
    group.role,
    Ci.nsIAccessibleRole.ROLE_RADIO_GROUP,
    "the group is a radio group"
  );
  Assert.equal(group.name, "Toolbar", "named by its aria-labelledby");
  for (const [value, name, description] of [
    ["a", "Above the page", "A row across the top."],
    ["b", "In the panel", "At the top of the panel."],
    ["c", "Plain", ""],
  ]) {
    const radio = await accessibleOf(choiceRadio(choiceOption(choice, value)));
    Assert.equal(radio.role, Ci.nsIAccessibleRole.ROLE_RADIOBUTTON);
    Assert.equal(radio.name, name, `${value} is named by its label`);
    Assert.equal(radio.description, description, `and described`);
  }
  const drawn = await accessibleOf(fieldInner(drawnLabel));
  Assert.equal(drawn.name, "Media", "a drawn label names the group");
  Assert.equal(drawn.description, "On sites", "and its line describes it");
});

add_task(async function options_added_later_join_the_group() {
  const choice = make("sval-choice", { "aria-label": "Later", value: "y" });
  stage(choice);
  await choiceDrawn(choice);
  choice.append(
    make("sval-choice-option", { value: "x" }, "X"),
    make("sval-choice-option", { value: "y" }, "Y")
  );
  await within(
    TestUtils.waitForCondition(
      () => choiceOption(choice, "y").checked,
      "the added option takes the group's value"
    ),
    5_000,
    "the added options"
  );
  await choiceDrawn(choice);
  Assert.ok(choiceRadio(choiceOption(choice, "y")).checked);
  Assert.equal(choiceOption(choice, "y").look, "list", "and its look");

  choice.look = "segments";
  await choiceDrawn(choice);
  Assert.ok(
    choice.options.every(option => option.look === "segments"),
    "a new look reaches every option"
  );
  const seen = eventsOf(choice);
  choiceOption(choice, "x").value = "z";
  await choiceDrawn(choice);
  await pickChoice(choice, "z");
  Assert.equal(choice.value, "z", "an option's new value is what it chooses");
  Assert.deepEqual(seen, ["input", "change"]);
});
