/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from head.js */

/**
 * Settings › Agents › Agent access through Tailscale (tailnet agents spec §4
 * to §6): the switch turns access on at once with the defaults, the card
 * offers sign-in until the node is signed in, then who can connect, picked
 * from the tailnet's own people, tags and devices, what agents can do, and
 * Advanced's site lists, each change saved at once. Each app and device that
 * has connected gets one entry, and the switch turned off ends access.
 * Tailscale access is a stand-in that records what it was asked, so no
 * helper starts and no login item is installed.
 */

const { ConfigNotWrittenError, SvalTailnet, DEFAULT_RULES, policyFromRules } =
  ChromeUtils.importESModule(
    "moz-src:///browser/components/sval/SvalTailnet.sys.mjs"
  );
const { SvalAgents } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgents.sys.mjs"
);
const { isWorkspaceStopped, stopWorkspace } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalAgentControl.sys.mjs"
);

const MockFilePicker = SpecialPowers.MockFilePicker;

add_setup(async function () {
  MockFilePicker.init(window.browsingContext);
  registerCleanupFunction(() => MockFilePicker.cleanup());
});

/** A Gecko rect may round to the device pixel on either side. */
const SLACK = 1;

/**
 * The tailnet the helper reports: two of the owner's devices, two tagged
 * `agents`, and one of another person's.
 */
const PEERS = [
  {
    name: "laptop",
    id: "nLaptop",
    tags: [],
    user: "me@example.com",
    owner: true,
  },
  {
    name: "phone",
    id: "nPhone",
    tags: [],
    user: "me@example.com",
    owner: true,
  },
  {
    name: "ci-1",
    id: "nCi1",
    tags: ["tag:agents"],
    user: "",
    owner: false,
  },
  {
    name: "ci-2",
    id: "nCi2",
    tags: ["tag:agents"],
    user: "",
    owner: false,
  },
  {
    name: "desk",
    id: "nDesk",
    tags: [],
    user: "sam@example.com",
    userName: "Sam Doe",
    owner: false,
  },
];

const RUNNING = Object.freeze({
  state: "running",
  dnsName: "box-sval.example.ts.net",
  login: "me@example.com",
  peers: PEERS,
});

/**
 * Puts a stand-in in place of Tailscale access until the task ends. It
 * keeps what it was given, and a helper that runs while access is on.
 *
 * @param {object} [start]
 * @param {boolean} [start.on]
 * @param {object} [start.status]
 * @param {object[]} [start.allowed]
 * @param {boolean} [start.signedIn] Whether the node has signed in before.
 * @returns {object}
 */
function standIn({
  on = false,
  status = { state: "off", peers: [] },
  allowed = [{ kind: "owner" }],
  signedIn = true,
} = {}) {
  const stand = {
    on,
    signedIn,
    helperRunning: on,
    current: on ? { rules: structuredClone(DEFAULT_RULES), allowed } : null,
    reported: status,
    calls: [],
    async isOn() {
      return this.on;
    },
    async status() {
      return this.reported;
    },
    async hasSignedIn() {
      return this.signedIn;
    },
    async settings() {
      return this.on ? structuredClone(this.current) : null;
    },
    async turnOn(options) {
      this.calls.push(["turnOn", structuredClone(options)]);
      this.on = true;
      this.helperRunning = true;
      this.current = structuredClone(options);
    },
    async turnOff(options) {
      this.calls.push(["turnOff", options]);
      this.on = false;
      this.helperRunning = false;
      this.current = null;
    },
    async setSettings(settings) {
      this.calls.push(["setSettings", structuredClone(settings)]);
      this.current = structuredClone(settings);
    },
    async signInWithKey(path) {
      this.calls.push(["signInWithKey", path]);
    },
    // What agent access asked of Tailscale access as it went on or off.
    follows: [],
    async follow(accessOn) {
      this.follows.push(accessOn);
      this.helperRunning = this.on && accessOn;
    },
  };
  SvalTailnet.setForTests(stand);
  atTaskEnd(() => SvalTailnet.setForTests(null));
  return stand;
}

/**
 * Opens Settings › Agents with agent access on, in `win`.
 *
 * @param {Window} [win]
 * @returns {Promise<{doc: Document, page: Window, byId: Function}>}
 */
async function openTailnetCard(win) {
  await agentAccessForTask();
  const view = await SvalSettingsTestUtils.open(win ? { win } : {});
  atTaskEnd(() => view.close());
  await view.show("agents");
  const page = view.window;
  const doc = page.document;
  const toggle = doc.getElementById("sval-tailnet-switch");
  await TestUtils.waitForCondition(
    () => !toggle.disabled,
    "the Tailscale switch can be used"
  );
  // Most of what a task reaches is in Tailscale details.
  doc.getElementById("sval-tailnet-details").open = true;
  return { doc, page, byId: id => doc.getElementById(id) };
}

/**
 * Opens the card on a signed-in node, and waits for who can connect.
 *
 * @param {object} [start] As `standIn` takes it.
 * @returns {Promise<object>} What `openTailnetCard` gives, and `stand`.
 */
async function openSignedIn(start = {}) {
  const stand = standIn({ on: true, status: RUNNING, ...start });
  const card = await openTailnetCard();
  await TestUtils.waitForCondition(
    () => card.byId("sval-tailnet-who"),
    "the card lists who can connect"
  );
  return { ...card, stand };
}

/**
 * Opens one dropdown of who can connect with a click, and resolves with its
 * menu once it shows.
 *
 * @param {Window} page
 * @param {"people"|"devices"} which
 * @returns {Promise<Element>}
 */
async function openPicker(page, which) {
  const button = page.document.getElementById(`sval-tailnet-${which}`);
  button.scrollIntoView({ block: "center" });
  const shown = BrowserTestUtils.waitForEvent(
    page.document,
    "popupshown",
    false,
    event => event.target.id === `sval-tailnet-${which}-menu`
  );
  EventUtils.synthesizeMouseAtCenter(button, {}, page);
  return (await within(shown, 5_000, `the ${which} menu showing`)).target;
}

/**
 * Closes a dropdown's menu, and waits for the card to be drawn again.
 *
 * @param {Element} menu
 */
async function closePicker(menu) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  menu.hidePopup();
  await within(hidden, 5_000, "the menu closing");
}

/**
 * @param {Element} menu
 * @param {string} key An item's id: an entry's key, `all` or `none`.
 * @returns {Element} The item.
 */
const pickerItem = (menu, key) =>
  menu.querySelector(`[data-sval-menu-id="${CSS.escape(key)}"]`);

/**
 * Presses an item of an open menu, as a click does.
 *
 * @param {Element} menu
 * @param {string} key
 */
function pick(menu, key) {
  menu.activateItem(pickerItem(menu, key));
}

/**
 * Presses Select All or None, which close the menu, and waits for it to
 * close.
 *
 * @param {Element} menu
 * @param {"all"|"none"} key
 */
async function pickAndClose(menu, key) {
  const hidden = BrowserTestUtils.waitForPopupEvent(menu, "hidden");
  pick(menu, key);
  await within(hidden, 5_000, `the menu closing after ${key}`);
}

/**
 * Waits for the stand-in's `count`th call, and gives it.
 *
 * @param {object} stand
 * @param {number} count
 * @returns {Promise<Array>}
 */
async function nthCall(stand, count) {
  await TestUtils.waitForCondition(
    () => stand.calls.length >= count,
    `call ${count} reaches Tailscale access`
  );
  return stand.calls[count - 1];
}

/**
 * Opens the card's Advanced section.
 *
 * @param {Function} byId
 */
async function openAdvanced(byId) {
  const advanced = byId("sval-tailnet-advanced");
  advanced.open = true;
  await advanced.updateComplete;
}

/**
 * Presses a button once it can be pressed, and waits for the site dialog.
 *
 * @param {Function} byId
 * @param {string} id
 * @returns {Promise<HTMLDialogElement>}
 */
async function openSiteDialog(byId, id) {
  const button = byId(id);
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(button) && !button.disabled,
    "the button can be pressed"
  );
  button.click();
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = byId("sval-tailnet-site-dialog");
    return dialog?.open;
  }, "the site dialog opens");
  return dialog;
}

/**
 * Waits for the dialog that asks to turn access off, and answers it.
 *
 * @param {Document} doc
 * @param {"ok"|"cancel"} answer
 * @returns {Promise<HTMLDialogElement>}
 */
async function answerTurnOff(doc, answer) {
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = doc.querySelector(
      'dialog.sval-confirm[data-state="tailnet-off"][open]'
    );
    return dialog;
  }, "turning off asks first");
  const closed = BrowserTestUtils.waitForEvent(dialog, "close");
  dialog.querySelector(`[data-button="${answer}"]`).click();
  await within(closed, 10_000, "the dialog closing");
  return dialog;
}

/**
 * A browser window this short, closed when the task ends.
 *
 * @param {number} height
 * @returns {Promise<Window>}
 */
async function shortWindow(height) {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    10_000,
    "a window opening"
  );
  atTaskEnd(() =>
    within(BrowserTestUtils.closeWindow(win), 10_000, "the window closing")
  );
  const resized = BrowserTestUtils.waitForEvent(win, "resize");
  win.resizeTo(900, height);
  await within(resized, 10_000, "the window shrinking");
  await windowStill(win);
  return win;
}

add_task(async function on_turns_access_on_at_once_with_the_defaults() {
  const stand = standIn();
  const { doc, byId } = await openTailnetCard();
  Assert.equal(
    byId("sval-tailnet-body").children.length,
    0,
    "off, the card holds only the switch"
  );
  const toggle = byId("sval-tailnet-switch");
  toggle.scrollIntoView({ block: "center" });
  toggle.inputEl.click();
  Assert.deepEqual(await nthCall(stand, 1), [
    "turnOn",
    { rules: DEFAULT_RULES, allowed: [{ kind: "owner" }] },
  ]);
  Assert.ok(!doc.querySelector("dialog[open]"), "no modal asks first");
  await TestUtils.waitForCondition(
    () => toggle.checked,
    "the switch shows access on"
  );
});

add_task(async function a_failed_turn_on_says_so_in_the_card() {
  const stand = standIn();
  stand.turnOn = async () => {
    throw new Error("the user turned the login item off");
  };
  const { byId } = await openTailnetCard();
  const toggle = byId("sval-tailnet-switch");
  toggle.scrollIntoView({ block: "center" });
  toggle.inputEl.click();
  const message = byId("sval-tailnet-message");
  await TestUtils.waitForCondition(
    () => message.dataset.error === "turn-on",
    "the card says access couldn't turn on"
  );
  Assert.ok(BrowserTestUtils.isVisible(message));
  Assert.ok(!toggle.checked, "the switch shows access off");
});

add_task(async function not_signed_in_offers_sign_in_and_an_auth_key() {
  const stand = standIn({
    on: true,
    status: {
      state: "needs_login",
      authURL: "https://login.tailscale.com/a/abc",
      peers: [],
    },
  });
  const { byId } = await openTailnetCard();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in"),
    "the card offers sign-in"
  );
  Assert.ok(BrowserTestUtils.isVisible(byId("sval-tailnet-sign-in")));
  const advanced = byId("sval-tailnet-advanced");
  Assert.ok(!advanced.open, "Advanced starts collapsed");
  const key = byId("sval-tailnet-key");
  Assert.ok(advanced.contains(key), "the auth key is in Advanced");
  for (const id of [
    "sval-tailnet-who",
    "sval-tailnet-access",
    "sval-tailnet-address",
    "sval-tailnet-sites",
  ]) {
    Assert.ok(!byId(id), `${id} waits for sign-in`);
  }

  const keyPath = tempPath("sval-tailscale-key");
  await IOUtils.writeUTF8(keyPath, "tskey-auth-test");
  const file = await IOUtils.getFile(keyPath);
  MockFilePicker.setFiles([file]);
  MockFilePicker.returnValue = MockFilePicker.returnOK;
  await openAdvanced(byId);
  key.click();
  Assert.deepEqual(await nthCall(stand, 1), ["signInWithKey", file.path]);
});

add_task(async function signed_in_offers_people_and_devices_to_pick() {
  const { page, byId } = await openSignedIn();
  const people = byId("sval-tailnet-people");
  const devices = byId("sval-tailnet-devices");
  Assert.equal(
    people.textContent.trim(),
    "You (me@example.com)",
    "only my devices at first, named with my login"
  );
  Assert.equal(devices.textContent.trim(), "None added", "and no device apart");
  Assert.less(
    people.getBoundingClientRect().right,
    devices.getBoundingClientRect().left + SLACK,
    "people on the left, devices on the right"
  );
  Assert.ok(
    !byId("sval-tailnet-login"),
    "the login shows in the connected line and People alone"
  );
  Assert.ok(!page.document.querySelector("[data-warning]"), "no warning");

  const menu = await openPicker(page, "people");
  const labels = [...menu.querySelectorAll("menuitem")].map(item => [
    item.getAttribute("data-sval-menu-id"),
    item.getAttribute("label"),
    item.hasAttribute("checked"),
  ]);
  Assert.deepEqual(labels, [
    ["all", "Select All", false],
    ["none", "None", false],
    ["owner", "You (me@example.com)", true],
    ["user:sam@example.com", "Sam Doe (sam@example.com)", false],
    ["tag:tag:agents", "Devices tagged agents (2)", false],
  ]);
  await closePicker(menu);

  const deviceMenu = await openPicker(page, "devices");
  Assert.deepEqual(
    [...deviceMenu.querySelectorAll("menuitem[type=checkbox]")].map(item => [
      item.getAttribute("data-sval-menu-id"),
      item.getAttribute("label"),
    ]),
    PEERS.map(peer => [`device:${peer.id}`, peer.name]),
    "each device by name"
  );
  await closePicker(deviceMenu);

  Assert.equal(byId("sval-tailnet-access").value, "full", "agents act");
  for (const [id, label] of [
    ["downloads", "Agents can download files"],
    ["uploads", "Agents can upload files from a selected folder"],
    ["devtools", "Agents can use developer tools"],
  ]) {
    Assert.ok(!byId(`sval-tailnet-${id}`).checked, `${id} is off`);
    Assert.equal(byId(`sval-tailnet-${id}`).label, label);
  }
  Assert.ok(byId("sval-tailnet-isolated").checked, "agents are isolated");
  Assert.ok(
    !BrowserTestUtils.isVisible(byId("sval-tailnet-combination")),
    "the defaults need no warning"
  );
  Assert.ok(!byId("sval-tailnet-advanced").open, "Advanced is collapsed");
  Assert.ok(!byId("sval-tailnet-key"), "no auth key once signed in");
  Assert.equal(
    byId("sval-tailnet-address").value,
    "https://box-sval.example.ts.net/mcp"
  );
});

/**
 * A device the owner shared in from another tailnet runs under the owner's
 * login, which People lists once, as "You".
 */
add_task(async function the_owner_is_listed_once() {
  const shared = {
    name: "laptop.other.ts.net",
    id: "nShared",
    tags: [],
    user: "me@example.com",
    owner: false,
  };
  const { page } = await openSignedIn({
    status: { ...RUNNING, peers: [...PEERS, shared] },
  });
  const menu = await openPicker(page, "people");
  Assert.ok(pickerItem(menu, "owner"), "You");
  Assert.ok(
    !pickerItem(menu, "user:me@example.com"),
    "and not again as another person"
  );
  await closePicker(menu);
});

/**
 * The apps' setup instructions start collapsed, under a summary that names
 * them and shows the marks of the apps they cover.
 */
add_task(async function the_apps_setup_instructions_start_collapsed() {
  const { byId } = await openSignedIn();
  const apps = byId("sval-tailnet-apps");
  await apps.updateComplete;
  Assert.ok(!apps.open, "collapsed");
  Assert.deepEqual(
    [...apps.shadowRoot.querySelectorAll("summary .marks img")].map(img =>
      img.getAttribute("src").split("/").at(-1)
    ),
    ["claudecode.svg", "cursor.svg", "codex.svg"]
  );
  Assert.ok(
    apps.contains(byId("sval-tailnet-config-other")),
    "the other apps' line is inside"
  );
  Assert.ok(
    !byId("sval-tailnet-config-claude-code").checkVisibility(),
    "the lines wait for it to open"
  );
  Assert.ok(
    BrowserTestUtils.isVisible(byId("sval-tailnet-address")),
    "the address shows"
  );
});

add_task(async function each_pick_saves_the_list_and_warns_where_it_widens() {
  const { page, byId, stand } = await openSignedIn();
  let menu = await openPicker(page, "people");
  pick(menu, "tag:tag:agents");
  let [, saved] = await nthCall(stand, 1);
  Assert.deepEqual(saved.allowed, [
    { kind: "owner" },
    { kind: "tag", tag: "tag:agents" },
  ]);
  Assert.deepEqual(saved.rules, DEFAULT_RULES, "the rules stay");
  Assert.equal(menu.state, "open", "the menu stays open for the next pick");
  Assert.equal(
    byId("sval-tailnet-people").textContent.trim(),
    "1 person and 1 tag",
    "and the button shows the pick while it is open"
  );
  pick(menu, "user:sam@example.com");
  [, saved] = await nthCall(stand, 2);
  Assert.deepEqual(saved.allowed.at(-1), {
    kind: "user",
    login: "sam@example.com",
  });
  await closePicker(menu);
  await TestUtils.waitForCondition(
    () =>
      byId("sval-tailnet-people").textContent.trim() === "2 people and 1 tag",
    "the button says who is picked"
  );
  const warnings = [
    ...page.document.querySelectorAll("#sval-tailnet-body [data-warning]"),
  ].map(warning => warning.dataset.warning);
  Assert.deepEqual(warnings, ["tag", "user"], "the tag and person warned of");

  menu = await openPicker(page, "devices");
  pick(menu, "device:nCi1");
  [, saved] = await nthCall(stand, 3);
  Assert.deepEqual(saved.allowed.at(-1), {
    kind: "device",
    name: "ci-1",
    id: "nCi1",
  });
  await closePicker(menu);
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-devices").textContent.trim() === "ci-1",
    "one device shows by name"
  );

  menu = await openPicker(page, "devices");
  await pickAndClose(menu, "all");
  [, saved] = await nthCall(stand, 4);
  Assert.deepEqual(
    saved.allowed.filter(entry => entry.kind === "device").map(e => e.id),
    ["nCi1", "nLaptop", "nPhone", "nCi2", "nDesk"],
    "Select All picks every device"
  );
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-devices").textContent.trim() === "5 devices",
    "the button counts the devices"
  );

  menu = await openPicker(page, "people");
  await pickAndClose(menu, "none");
  [, saved] = await nthCall(stand, 5);
  Assert.ok(
    saved.allowed.every(entry => entry.kind === "device"),
    "None drops everyone the people menu lists, and keeps the devices"
  );
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-people").textContent.trim() === "None",
    "the button says none"
  );
  Assert.equal(stand.calls.length, 5, "one save for each pick");
});

add_task(async function an_entry_gone_from_the_tailnet_still_shows_picked() {
  const gone = [
    { kind: "owner" },
    { kind: "tag", tag: "tag:old" },
    { kind: "user", login: "gone@example.com" },
    { kind: "device", name: "old-box", id: "nGone" },
  ];
  const { page, stand } = await openSignedIn({ allowed: gone });
  let menu = await openPicker(page, "people");
  for (const [key, label] of [
    ["tag:tag:old", "Devices tagged old"],
    ["user:gone@example.com", "gone@example.com"],
  ]) {
    const item = pickerItem(menu, key);
    Assert.ok(item?.hasAttribute("checked"), `${key} is picked`);
    Assert.equal(item.getAttribute("label"), label, "with no count");
  }
  pick(menu, "tag:tag:old");
  const [, saved] = await nthCall(stand, 1);
  Assert.deepEqual(saved.allowed, [gone[0], gone[2], gone[3]]);
  await closePicker(menu);
  menu = await openPicker(page, "devices");
  Assert.ok(
    pickerItem(menu, "device:nGone").hasAttribute("checked"),
    "a device gone from the tailnet still shows, picked"
  );
  await closePicker(menu);
});

/**
 * Each press saves what the item showed after it, so pressing quickly never
 * stores one entry twice.
 */
add_task(async function a_quick_pick_unpick_pick_stores_the_entry_once() {
  const { page, stand } = await openSignedIn();
  const menu = await openPicker(page, "people");
  for (const want of [true, false, true]) {
    const item = pickerItem(menu, "tag:tag:agents");
    pick(menu, "tag:tag:agents");
    await TestUtils.waitForCondition(
      () => item.hasAttribute("checked") === want,
      "the item shows the press"
    );
  }
  const [, saved] = await nthCall(stand, 3);
  Assert.deepEqual(saved.allowed, [
    { kind: "owner" },
    { kind: "tag", tag: "tag:agents" },
  ]);
  await closePicker(menu);
});

/**
 * A menu in Settings answers the pointer: hovering an item highlights it,
 * through a status update while the menu is open, and a click on it runs
 * it. Settings loads neither of the sheets that keep a XUL window's item
 * parts out of the pointer's way and its text unselectable.
 */
add_task(async function a_menu_item_takes_a_hover_and_a_click() {
  const { page, stand } = await openSignedIn();
  await moveWindowOnScreen(window);
  const menu = await openPicker(page, "people");
  const item = pickerItem(menu, "tag:tag:agents");
  const box = item.getBoundingClientRect();
  const point = {
    screenX: item.screenX + box.width / 2,
    screenY: item.screenY + box.height / 2,
  };
  // A pointer moves across an item in steps, and Gecko lets the first move
  // after a menu opens go by (`gMenuJustOpenedOrClosedTime`). Each move
  // waits for the item to hear it: Windows hands over two moves sent
  // together as one, the one Gecko lets go by.
  await nativeMouse({
    type: "mousemove",
    screenX: point.screenX - 4,
    screenY: point.screenY,
    eventTargetToListen: item,
  });
  await nativeMouse({
    type: "mousemove",
    ...point,
    eventTargetToListen: item,
  });
  await TestUtils.waitForCondition(
    () => item.hasAttribute("_moz-menuactive"),
    "the hovered item is highlighted"
  );
  stand.reported = { ...RUNNING, peers: [...PEERS] };
  page.SvalAgentsSettings._tailnetDrawn = null;
  await page.SvalAgentsSettings._drawTailnet();
  Assert.equal(menu.state, "open", "a status update leaves the menu open");
  Assert.ok(item.isConnected, "with its items");
  Assert.ok(item.hasAttribute("_moz-menuactive"), "and the item highlighted");
  await nativeMouse({ type: "click", ...point });
  const [, saved] = await nthCall(stand, 1);
  Assert.deepEqual(saved.allowed.at(-1), { kind: "tag", tag: "tag:agents" });
  await closePicker(menu);
});

add_task(async function a_dropdown_menu_stays_inside_a_small_window() {
  standIn({ on: true, status: RUNNING });
  const win = await shortWindow(420);
  const { byId, page } = await openTailnetCard(win);
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-devices"),
    "the card is drawn"
  );
  const menu = await openPicker(page, "devices");
  const rect = menu.getOuterScreenRect();
  // The popup's window keeps room for the drawn shadow past the menu's
  // edge, as its negative margin.
  const room = -parseFloat(page.getComputedStyle(menu).marginLeft) || 0;
  const frame = {
    left: win.mozInnerScreenX,
    top: win.mozInnerScreenY,
    right: win.mozInnerScreenX + win.innerWidth,
    bottom: win.mozInnerScreenY + win.innerHeight,
  };
  Assert.greaterOrEqual(rect.left + room, frame.left - SLACK);
  Assert.greaterOrEqual(rect.top + room, frame.top - SLACK);
  Assert.lessOrEqual(rect.right - room, frame.right + SLACK);
  Assert.lessOrEqual(rect.bottom - room, frame.bottom + SLACK);
  await closePicker(menu);
});

add_task(async function what_agents_can_do_saves_each_change() {
  const { byId, stand } = await openSignedIn();
  let count = 0;
  const saved = async () => (await nthCall(stand, ++count))[1].rules;

  byId("sval-tailnet-access").querySelector('[value="read-only"]').click();
  Assert.equal((await saved()).access, "read-only");
  byId("sval-tailnet-downloads").inputEl.click();
  Assert.ok((await saved()).downloads);
  byId("sval-tailnet-devtools").inputEl.click();
  Assert.ok((await saved()).devtools);

  const folder = tempPath("sval-outbox");
  await IOUtils.makeDirectory(folder);
  MockFilePicker.useDirectory(folder);
  byId("sval-tailnet-uploads").inputEl.click();
  Assert.equal((await saved()).uploadsFolder, folder, "uploads ask a folder");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(byId("sval-tailnet-folder")),
    "the folder shows"
  );
  byId("sval-tailnet-uploads").inputEl.click();
  Assert.equal((await saved()).uploadsFolder, null, "off clears the folder");

  byId("sval-tailnet-isolated").inputEl.click();
  Assert.ok(!(await saved()).isolated);
  Assert.ok(
    !BrowserTestUtils.isVisible(byId("sval-tailnet-combination")),
    "only reading needs no warning"
  );
  byId("sval-tailnet-access").querySelector('[value="full"]').click();
  Assert.equal((await saved()).access, "full");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(byId("sval-tailnet-combination")),
    "acting with my sign-ins is warned of"
  );
  Assert.equal(stand.calls.length, count, "one save for each change");
});

/**
 * A change is one write to the store. A list that then doesn't reach the
 * helper's config is said as that, since the change is saved.
 */
add_task(async function a_list_that_misses_the_helper_says_it_saved() {
  const { page, byId, stand } = await openSignedIn();
  stand.setSettings = async settings => {
    stand.calls.push(["setSettings", settings]);
    stand.current = structuredClone(settings);
    throw new ConfigNotWrittenError(new Error("the rename failed"));
  };
  const menu = await openPicker(page, "devices");
  pick(menu, "device:nDesk");
  const message = byId("sval-tailnet-message");
  await TestUtils.waitForCondition(
    () => message.dataset.error === "list",
    "the card says the list didn't arrive"
  );
  Assert.equal(stand.calls.length, 1, "one save");
  await closePicker(menu);
});

add_task(async function a_site_of_its_own_is_added_edited_and_removed() {
  const { doc, byId, stand } = await openSignedIn();
  await openAdvanced(byId);
  const dialog = await openSiteDialog(byId, "sval-tailnet-add-site");
  const field = byId("sval-tailnet-site-name");
  Assert.equal(doc.activeElement, field, "the site is ready to type");
  Assert.deepEqual(
    [...byId("sval-tailnet-site-access").querySelectorAll("[value]")].map(
      option => option.getAttribute("value")
    ),
    ["full", "read-only"],
    "Read and act or Only read"
  );
  for (const id of ["downloads", "uploads", "devtools"]) {
    Assert.deepEqual(
      [...byId(`sval-tailnet-site-${id}`).querySelectorAll("[value]")].map(
        option => option.getAttribute("value")
      ),
      ["allow", "deny"],
      `${id} is Allow or Deny`
    );
  }

  field.value = "not a site";
  byId("sval-tailnet-site-ok").click();
  await TestUtils.waitForCondition(() => field.error, "the field says why");
  Assert.ok(dialog.open, "and the dialog stays open");
  Assert.equal(stand.calls.length, 0, "nothing is saved");

  field.value = "https://Example.com/path";
  byId("sval-tailnet-site-access").querySelector('[value="read-only"]').click();
  byId("sval-tailnet-site-devtools").querySelector('[value="allow"]').click();
  const closed = BrowserTestUtils.waitForEvent(dialog, "close");
  byId("sval-tailnet-site-ok").click();
  await within(closed, 10_000, "the dialog closing");
  let [, saved] = await nthCall(stand, 1);
  Assert.deepEqual(saved.rules.sites, {
    "example.com": {
      access: "read-only",
      downloads: false,
      devtools: true,
      uploadsFolder: null,
    },
  });

  const row = () =>
    byId("sval-tailnet-sites")?.querySelector('[data-site="example.com"]');
  await TestUtils.waitForCondition(row, "the site is listed");
  Assert.ok(byId("sval-tailnet-advanced").open, "Advanced stays open");
  row().querySelector('[data-action="edit"]').click();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-site-dialog")?.open,
    "Edit opens the site dialog"
  );
  Assert.equal(byId("sval-tailnet-site-name").value, "example.com");
  Assert.equal(byId("sval-tailnet-site-access").value, "read-only");
  Assert.equal(byId("sval-tailnet-site-devtools").value, "allow");
  byId("sval-tailnet-site-access").querySelector('[value="full"]').click();
  byId("sval-tailnet-site-ok").click();
  [, saved] = await nthCall(stand, 2);
  Assert.equal(saved.rules.sites["example.com"].access, "full");

  await TestUtils.waitForCondition(
    () => row() && !byId("sval-tailnet-site-dialog"),
    "the dialog has gone"
  );
  row().querySelector('[data-action="remove"]').click();
  [, saved] = await nthCall(stand, 3);
  Assert.deepEqual(saved.rules.sites, {}, "Remove removes the site");
});

add_task(async function uploads_allowed_on_a_site_ask_for_a_folder() {
  const { byId, stand } = await openSignedIn();
  await openAdvanced(byId);
  await openSiteDialog(byId, "sval-tailnet-add-site");
  const folder = tempPath("sval-site-outbox");
  await IOUtils.makeDirectory(folder);
  MockFilePicker.useDirectory(folder);
  let okWhilePicking = null;
  MockFilePicker.showCallback = () => {
    okWhilePicking = byId("sval-tailnet-site-ok").disabled;
  };
  atTaskEnd(() => (MockFilePicker.showCallback = null));
  byId("sval-tailnet-site-uploads").querySelector('[value="allow"]').click();
  const shown = byId("sval-tailnet-site-folder");
  await TestUtils.waitForCondition(
    () =>
      BrowserTestUtils.isVisible(shown) && shown.textContent.includes(folder),
    "the chosen folder shows under Uploads"
  );
  Assert.strictEqual(okWhilePicking, true, "Add waits for the folder");
  Assert.ok(!byId("sval-tailnet-site-ok").disabled, "and can be pressed after");
  byId("sval-tailnet-site-name").value = "example.com";
  byId("sval-tailnet-site-ok").click();
  const [, saved] = await nthCall(stand, 1);
  Assert.equal(saved.rules.sites["example.com"].uploadsFolder, folder);
});

add_task(async function a_failed_helper_still_offers_an_auth_key() {
  standIn({ on: true, status: { state: "failed", peers: [] } });
  const { byId } = await openTailnetCard();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-key"),
    "the auth key is offered"
  );
  Assert.ok(
    byId("sval-tailnet-advanced").contains(byId("sval-tailnet-key")),
    "in Advanced"
  );
  Assert.ok(!byId("sval-tailnet-sign-in"), "no sign-in link to follow");
  Assert.ok(!byId("sval-tailnet-who"), "who can connect waits for sign-in");
});

add_task(async function a_site_agents_cant_open_is_added_and_removed() {
  const { byId, stand } = await openSignedIn();
  await openAdvanced(byId);
  const dialog = await openSiteDialog(byId, "sval-tailnet-add-blocked");
  Assert.equal(dialog.dataset.list, "blocked");
  Assert.ok(!byId("sval-tailnet-site-access"), "the site field alone");
  byId("sval-tailnet-site-name").value = "ads.example";
  byId("sval-tailnet-site-ok").click();
  let [, saved] = await nthCall(stand, 1);
  Assert.deepEqual(saved.rules.blocked, ["ads.example"]);
  let row;
  await TestUtils.waitForCondition(() => {
    row = byId("sval-tailnet-blocked")?.querySelector(
      '[data-site="ads.example"]'
    );
    return row;
  }, "the site is listed");
  row.querySelector('[data-action="remove"]').click();
  [, saved] = await nthCall(stand, 2);
  Assert.deepEqual(saved.rules.blocked, []);
});

/**
 * Opens the site dialog from `button` in a short window, and checks that
 * the dialog lies inside the window and its answer scrolls into view.
 *
 * @param {string} button
 */
async function siteDialogFitsSmallWindow(button) {
  standIn({ on: true, status: RUNNING });
  const win = await shortWindow(420);
  const { byId, page } = await openTailnetCard(win);
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-advanced"),
    "the card is drawn"
  );
  await openAdvanced(byId);
  byId(button).scrollIntoView({ block: "center" });
  const dialog = await openSiteDialog(byId, button);
  const card = dialog.querySelector("sval-dialog");
  const box = card.getBoundingClientRect();
  Assert.greaterOrEqual(box.top, -SLACK, "the card's top is on the page");
  Assert.lessOrEqual(
    box.bottom,
    page.innerHeight + SLACK,
    "the card's bottom is on the page"
  );
  Assert.greaterOrEqual(box.left, -SLACK);
  Assert.lessOrEqual(box.right, page.innerWidth + SLACK);
  const ok = byId("sval-tailnet-site-ok");
  ok.scrollIntoView({ block: "end" });
  Assert.lessOrEqual(
    ok.getBoundingClientRect().bottom,
    card.getBoundingClientRect().bottom + SLACK,
    "Add scrolls into view inside the card"
  );
  dialog.close();
}

add_task(async function the_site_dialog_stays_inside_a_small_window() {
  await siteDialogFitsSmallWindow("sval-tailnet-add-site");
});

add_task(async function the_blocked_site_dialog_stays_inside_a_small_window() {
  await siteDialogFitsSmallWindow("sval-tailnet-add-blocked");
});

/**
 * With agent access off the Tailscale switch can't be changed, keeps its
 * place, and says why, and Tailscale details are hidden.
 */
add_task(async function with_agent_access_off_the_switch_waits_for_it() {
  standIn();
  const view = await SvalSettingsTestUtils.open({});
  atTaskEnd(() => view.close());
  await view.show("agents");
  const doc = view.window.document;
  const body = doc.getElementById("sval-tailnet-body");
  await TestUtils.waitForCondition(
    () => body.dataset.state === "no-store",
    "the card knows agent access is off"
  );
  const toggle = doc.getElementById("sval-tailnet-switch");
  Assert.ok(toggle.disabled, "the Tailscale switch can't be turned on");
  Assert.ok(BrowserTestUtils.isVisible(toggle), "and keeps its place");
  Assert.ok(
    !BrowserTestUtils.isVisible(doc.getElementById("sval-tailnet-details")),
    "Tailscale details are hidden"
  );
});

/**
 * Tailscale access left on while agent access is off shows on, and can't
 * be turned off until agent access is on.
 */
add_task(async function with_agent_access_off_access_shows_paused() {
  const stand = standIn({ on: true, status: RUNNING });
  const view = await SvalSettingsTestUtils.open({});
  atTaskEnd(() => view.close());
  await view.show("agents");
  const doc = view.window.document;
  const toggle = doc.getElementById("sval-tailnet-switch");
  await TestUtils.waitForCondition(
    () => toggle.checked && toggle.disabled,
    "the switch shows access on, and can't be changed"
  );
  Assert.equal(
    doc.getElementById("sval-tailnet-body").dataset.state,
    "paused",
    "the card knows Tailscale access waits for agent access"
  );
  Assert.ok(
    !BrowserTestUtils.isVisible(doc.getElementById("sval-tailnet-details")),
    "Tailscale details are hidden"
  );
  Assert.ok(
    !BrowserTestUtils.isVisible(doc.getElementById("sval-tailnet-connected")),
    "with no status line"
  );
  Assert.deepEqual(stand.calls, [], "nothing is turned off");
});

/**
 * Under the switch, a signed-in node shows its status alone; everything
 * else is in Tailscale details, closed until the user opens it, and Settings
 * search finds what is in it.
 */
add_task(async function tailscale_details_hold_the_rest_closed() {
  standIn({ on: true, status: RUNNING });
  await agentAccessForTask();
  const view = await SvalSettingsTestUtils.open({});
  atTaskEnd(() => view.close());
  await view.show("agents");
  const doc = view.window.document;
  const byId = id => doc.getElementById(id);
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-who"),
    "the card lists who can connect"
  );
  const details = byId("sval-tailnet-details");
  Assert.ok(BrowserTestUtils.isVisible(details), "Tailscale details show");
  Assert.ok(!details.open, "closed to begin with");
  Assert.ok(
    BrowserTestUtils.isVisible(byId("sval-tailnet-connected")),
    "the status line is under the switch"
  );
  for (const id of [
    "sval-tailnet-address",
    "sval-tailnet-apps",
    "sval-tailnet-who",
    "sval-tailnet-access",
    "sval-tailnet-advanced",
  ]) {
    Assert.ok(details.contains(byId(id)), `${id} is in Tailscale details`);
  }
  Assert.equal(byId("sval-tailnet-top").children.length, 0, "and nothing else");

  await view.search("Who can connect");
  await TestUtils.waitForCondition(
    () => details.open,
    "a search for what is in it opens it"
  );
});

add_task(async function rows_group_workspaces_by_app_and_device() {
  standIn({ on: true, status: RUNNING });
  await agentAccessForTask();
  const store = SvalAgents.store;
  const { agentId } = await store.pairUnattended({
    label: "Agent access through Tailscale",
    isolated: true,
    policy: policyFromRules(DEFAULT_RULES),
  });
  atTaskEnd(() => SvalAgents.unpair(agentId));
  const callers = [
    ["Cursor", "devbox"],
    ["Cursor", "devbox"],
    ["Claude Code", "laptop"],
  ];
  const ids = [];
  for (const [client, device] of callers) {
    const id = await SvalPanel.engine.mutate({
      kind: "addAgentWorkspace",
      name: client,
      agentLabel: "Agent access through Tailscale",
      id: crypto.randomUUID(),
      now: Date.now(),
      isolated: false,
    });
    ids.push(id);
    atTaskEnd(() => removeWorkspace(id));
    atTaskEnd(() => stopWorkspace(id, false));
    await store.addWorkspace(agentId, id, {
      task: client,
      caller: { login: "someone@example.com", device, tags: [], client },
    });
  }
  await SvalPanel.refresh();

  const { doc } = await openTailnetCard();
  const rows = () => [
    ...(doc.getElementById("sval-tailnet-entries")?.children ?? []),
  ];
  await TestUtils.waitForCondition(
    () => rows().length === 2 && rows()[0].dataset.count === "2",
    "one entry per app and device"
  );
  Assert.deepEqual(
    rows().map(row => row.dataset.entry),
    ["Cursor on devbox", "Claude Code on laptop"]
  );
  Assert.equal(
    doc.getElementById("sval-tailnet-config-claude-code").value,
    "claude mcp add --transport http sval https://box-sval.example.ts.net/mcp"
  );

  const button = (row, action) =>
    row.querySelector(`sval-button[data-action="${action}"]`);
  button(rows()[0], "stop").click();
  Assert.ok(
    isWorkspaceStopped(ids[0]) && isWorkspaceStopped(ids[1]),
    "Stop stops both of the entry's Workspaces"
  );
  Assert.ok(!isWorkspaceStopped(ids[2]), "and leaves the other entry's alone");
  await TestUtils.waitForCondition(
    () => rows()[0].dataset.stopped === "true",
    "a stopped entry offers Resume"
  );

  button(rows()[1], "delete").click();
  let confirm;
  await TestUtils.waitForCondition(() => {
    confirm = doc.querySelector(
      'dialog.sval-confirm[data-state="tailnet-delete"][open]'
    );
    return confirm;
  }, "deleting asks first");
  confirm.querySelector('[data-button="ok"]').click();
  await TestUtils.waitForCondition(
    async () => !(ids[2] in ((await SvalPanel.engine.tree()).nodes ?? {})),
    "the entry's Workspace is deleted"
  );
  await TestUtils.waitForCondition(
    () => rows().length === 1,
    "and the entry has gone with the entry's last Workspace"
  );
});

add_task(async function off_ends_sessions() {
  const stand = standIn({ on: true });
  const { doc } = await openTailnetCard();
  const toggle = doc.getElementById("sval-tailnet-switch");
  await TestUtils.waitForCondition(() => toggle.checked, "access shows on");
  toggle.scrollIntoView({ block: "center" });
  toggle.inputEl.click();
  await answerTurnOff(doc, "cancel");
  Assert.ok(toggle.checked, "Cancel leaves access on");
  Assert.deepEqual(stand.calls, [], "and turns nothing off");
  toggle.inputEl.click();
  await answerTurnOff(doc, "ok");
  await TestUtils.waitForCondition(
    () => !stand.helperRunning,
    "turning the switch off stops the helper"
  );
  Assert.deepEqual(stand.calls, [["turnOff", undefined]]);
  await TestUtils.waitForCondition(
    () => !toggle.checked && !doc.getElementById("sval-tailnet-helper"),
    "the card shows access off"
  );
});

add_task(async function a_signed_in_node_says_which_tailnet_it_is_on() {
  const { byId } = await openSignedIn();
  const line = byId("sval-tailnet-connected");
  await TestUtils.waitForCondition(
    () => BrowserTestUtils.isVisible(line),
    "the card says it is connected"
  );
  Assert.ok(line.classList.contains("sval-agents-status"), "as Agent control");
  Assert.equal(line.dataset.state, "on");
  Assert.stringContains(line.textContent, "example.ts.net", "the tailnet");
  Assert.stringContains(line.textContent, RUNNING.login, "and the login");
  Assert.ok(
    !byId("sval-tailnet-details").contains(line),
    "under the switch, outside Tailscale details"
  );
});

add_task(async function not_signed_in_says_nothing_of_a_tailnet() {
  standIn({
    on: true,
    status: { state: "needs_login", authURL: "https://x.example/", peers: [] },
  });
  const { byId } = await openTailnetCard();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in"),
    "the card offers sign-in"
  );
  Assert.ok(!BrowserTestUtils.isVisible(byId("sval-tailnet-connected")));
});

add_task(async function each_apps_setup_line_shows_its_mark() {
  const { byId } = await openSignedIn();
  const apps = byId("sval-tailnet-apps");
  apps.open = true;
  await apps.updateComplete;
  const marks = [...apps.querySelectorAll(".sval-app-line")].map(line => {
    const img = line.firstElementChild;
    Assert.equal(img.localName, "img", "the mark comes first");
    Assert.equal(img.getAttribute("alt"), "", "and is decorative");
    return img.getAttribute("src").split("/").at(-1);
  });
  Assert.deepEqual(marks, [
    "claudecode.svg",
    "cursor.svg",
    "codex.svg",
    "agent-robot.svg",
  ]);
});

add_task(async function the_turn_off_dialog_stays_inside_a_small_window() {
  standIn({ on: true, status: RUNNING });
  const win = await shortWindow(420);
  const { byId, page } = await openTailnetCard(win);
  const toggle = byId("sval-tailnet-switch");
  await TestUtils.waitForCondition(() => toggle.checked, "access shows on");
  toggle.scrollIntoView({ block: "center" });
  toggle.inputEl.click();
  let dialog;
  await TestUtils.waitForCondition(() => {
    dialog = page.document.querySelector(
      'dialog.sval-confirm[data-state="tailnet-off"][open]'
    );
    return dialog;
  }, "turning off asks first");
  const box = dialog.querySelector("sval-dialog").getBoundingClientRect();
  Assert.greaterOrEqual(box.top, -SLACK);
  Assert.lessOrEqual(box.bottom, page.innerHeight + SLACK);
  Assert.greaterOrEqual(box.left, -SLACK);
  Assert.lessOrEqual(box.right, page.innerWidth + SLACK);
  await answerTurnOff(page.document, "cancel");
});

/**
 * A turn-off that fails partway, then a turn-on: the node's sign-in is
 * gone, so the card offers Sign In, whatever it showed before.
 */
add_task(async function a_turn_on_after_a_failed_turn_off_offers_sign_in() {
  const stand = standIn({ on: true, status: RUNNING });
  stand.turnOff = async () => {
    stand.calls.push(["turnOff"]);
    stand.on = false;
    throw new Error("the Tailscale helper did not stop in time");
  };
  stand.turnOn = async options => {
    stand.calls.push(["turnOn", options]);
    stand.on = true;
    stand.current = structuredClone(options);
    stand.signedIn = false;
    stand.reported = { state: "starting", peers: [] };
  };
  const { doc, byId } = await openTailnetCard();
  const toggle = byId("sval-tailnet-switch");
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-who"),
    "the card shows a signed-in node"
  );
  toggle.scrollIntoView({ block: "center" });
  toggle.inputEl.click();
  await answerTurnOff(doc, "ok");
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-message").dataset.error === "turn-off",
    "the card says turning off failed"
  );
  await TestUtils.waitForCondition(
    () => !toggle.checked && !toggle.disabled,
    "access reads off"
  );
  toggle.inputEl.click();
  await TestUtils.waitForCondition(
    () => byId("sval-tailnet-sign-in"),
    "turning on again offers Sign In"
  );
  Assert.ok(!byId("sval-tailnet-state"), "with no Connecting line");
});

/**
 * Agent access going off pauses Tailscale access, with its settings kept,
 * and coming on brings it back, whether Settings is open or not.
 */
add_task(async function agent_access_pauses_and_resumes_tailscale_access() {
  const stand = standIn({ on: true });
  const { doc } = await openTailnetCard();
  await TestUtils.waitForCondition(
    () => stand.follows.at(-1) === true,
    "agent access on lets Tailscale access run"
  );
  const toggle = doc.getElementById("sval-agents-enabled");
  toggle.scrollIntoView({ block: "center" });
  toggle.click();
  await TestUtils.waitForCondition(
    () => stand.follows.at(-1) === false && !stand.helperRunning,
    "agent access off stops the helper"
  );
  const body = doc.getElementById("sval-tailnet-body");
  await TestUtils.waitForCondition(
    () => body.dataset.state === "paused",
    "the card says Tailscale access waits for agent access"
  );
  Assert.ok(stand.on, "Tailscale access stays on");
  Assert.deepEqual(stand.calls, [], "nothing of it is turned off or erased");

  toggle.click();
  await TestUtils.waitForCondition(
    () => stand.follows.at(-1) === true && stand.helperRunning,
    "agent access on starts the helper again"
  );
  await TestUtils.waitForCondition(
    () => body.dataset.state !== "paused",
    "the card shows Tailscale access again"
  );
});
