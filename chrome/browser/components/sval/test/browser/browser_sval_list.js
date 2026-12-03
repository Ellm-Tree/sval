/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/**
 * `sval-list` and `sval-row` (`elements/sval-list.mjs`) and `sval-link`
 * (`elements/sval-link.mjs`): a list reads as a list of its rows, a row at
 * level 2 as a nested item and a row outside a list as nothing of its own;
 * a row's padding, dividers and hover come from its tokens; a link is a
 * link named by its content, which a click and Enter follow unless a
 * listener cancels them. The browser window registers all three
 * (`SvalWindow.mount`).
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
    "position: fixed; inset-block-start: 120px; inset-inline-start: 120px; z-index: 2147483647; display: flex; flex-direction: column; gap: 8px; padding: 8px; width: 420px";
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
 * @param {...Element} els
 * @returns {Promise<void>} once `els` have drawn.
 */
async function drawn(...els) {
  for (const el of els) {
    await fieldDrawn(el);
  }
}

add_task(async function a_list_reads_as_a_list_of_its_rows() {
  const first = make("sval-row", {}, make("span", {}, "example.com"));
  const nested = make(
    "sval-row",
    { level: "2" },
    make("span", {}, "mail.example.com")
  );
  const list = make("sval-list", { "aria-label": "Your sites" }, first, nested);
  const alone = make("sval-row", { id: "probe-alone" }, "A setting's row");
  stage(list, alone);
  await drawn(list, first, nested, alone);
  for (const tag of ["sval-list", "sval-row"]) {
    Assert.ok(customElements.get(tag), `the window registers ${tag}`);
  }

  const acc = await accessibleOf(list);
  Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_LIST, "a list");
  Assert.equal(acc.name, "Your sites", "named by its aria-label");
  Assert.equal(acc.childCount, 2, "of its two rows");
  for (const row of [first, nested]) {
    const item = await accessibleOf(row);
    Assert.equal(item.role, Ci.nsIAccessibleRole.ROLE_LISTITEM);
  }
  const level = {};
  (await accessibleOf(nested)).groupPosition(level, {}, {});
  Assert.equal(level.value, 2, "a level 2 row is nested");

  const lone = await accessibleOf(document.getElementById("probe-alone"));
  Assert.notEqual(
    lone?.role,
    Ci.nsIAccessibleRole.ROLE_LISTITEM,
    "a row outside a list is no list item"
  );

  // A row moved into a list becomes one of its items.
  list.append(alone);
  await drawn(alone);
  Assert.equal(
    (await accessibleOf(alone)).role,
    Ci.nsIAccessibleRole.ROLE_LISTITEM
  );
});

add_task(async function a_rows_look_comes_from_its_tokens() {
  const rows = ["one", "two"].map(text =>
    make("sval-row", { clickable: "" }, make("span", {}, text))
  );
  const list = make("sval-list", { "aria-label": "Probe" }, ...rows);
  list.style.cssText = [
    "--sval-list-gap: 5px",
    "--sval-row-min-height: 52px",
    "--sval-row-padding-block: 8px",
    "--sval-row-padding-inline: 12px",
    "--sval-row-margin-inline: -12px",
    "--sval-row-divider: 1px solid rgb(10, 20, 30)",
    "--sval-row-hover-fill: rgb(1, 2, 3)",
    "--sval-row-indent: 22px",
  ].join(";");
  stage(list);
  await drawn(list, ...rows);
  const box = row => row.shadowRoot.getElementById("row");
  const cs = el => getComputedStyle(el);
  Assert.equal(cs(list).rowGap, "5px", "the gap between rows");
  Assert.equal(cs(box(rows[0])).minHeight, "52px");
  Assert.equal(cs(box(rows[0])).paddingTop, "8px");
  Assert.equal(cs(box(rows[0])).paddingLeft, "12px");
  Assert.equal(cs(box(rows[0])).marginLeft, "-12px", "reaching past the list");
  Assert.equal(cs(box(rows[0])).borderTopWidth, "1px", "a divider on top");
  Assert.equal(cs(box(rows[0])).borderTopColor, "rgb(10, 20, 30)");
  Assert.equal(cs(box(rows[0])).borderBottomWidth, "0px", "and none below");
  Assert.equal(
    cs(box(rows[0])).cursor,
    "auto",
    "a clickable row keeps the arrow"
  );

  InspectorUtils.addPseudoClassLock(rows[0], ":hover");
  Assert.equal(cs(box(rows[0])).backgroundColor, "rgb(1, 2, 3)", "hovered");
  InspectorUtils.removePseudoClassLock(rows[0], ":hover");
  Assert.equal(
    InspectorUtils.colorToRGBA(cs(box(rows[0])).backgroundColor).a,
    0,
    "and no fill of its own, so a see-through window shows through"
  );

  rows[1].level = 2;
  await drawn(rows[1]);
  Assert.equal(
    cs(box(rows[1])).paddingLeft,
    "34px",
    "a nested row is indented by its token"
  );

  const plain = make("sval-row", {}, "Plain");
  stage(plain);
  await drawn(plain);
  Assert.equal(cs(box(plain)).borderTopWidth, "0px", "no divider by default");
  Assert.equal(cs(box(plain)).cursor, "auto", "nor a pointer");
});

add_task(async function a_link_is_followed_unless_cancelled() {
  const link = make(
    "sval-link",
    { href: "#probe-target", "aria-describedby": "probe-why" },
    make("span", {}, "example.com")
  );
  const why = make("span", { id: "probe-why" }, "Blocks trackers");
  const plain = make("sval-link", { href: "#x", look: "plain" }, "Plain");
  stage(link, why, plain);
  await drawn(link, plain);
  Assert.ok(customElements.get("sval-link"), "the window registers sval-link");
  const inner = link.shadowRoot.querySelector("a");
  const acc = await accessibleOf(inner);
  Assert.equal(acc.role, Ci.nsIAccessibleRole.ROLE_LINK, "a link");
  Assert.equal(acc.name, "example.com", "named by its content");
  Assert.equal(acc.description, "Blocks trackers", "and described");

  const clicks = [];
  link.addEventListener("click", event => {
    clicks.push(event.target);
    event.preventDefault();
  });
  EventUtils.synthesizeMouseAtCenter(inner, {});
  Assert.equal(clicks.length, 1, "a click reaches the element");
  Assert.ok(link.contains(clicks[0]), "on its content");
  link.focus();
  Assert.equal(link.shadowRoot.activeElement, inner, "focus() reaches it");
  EventUtils.synthesizeKey("KEY_Enter");
  Assert.equal(clicks.length, 2, "Enter clicks it");
  link.click();
  Assert.equal(clicks.length, 3, "and click() does too");

  const cs = el => getComputedStyle(el.shadowRoot.querySelector("a"));
  Assert.notDeepEqual(
    InspectorUtils.colorToRGBA(cs(link).color),
    InspectorUtils.colorToRGBA(cs(plain).color),
    "the plain look keeps the page's ink"
  );
  link.style.setProperty("--sval-link-ink", "rgb(4, 5, 6)");
  Assert.equal(cs(link).color, "rgb(4, 5, 6)", "its ink is a token");
});
