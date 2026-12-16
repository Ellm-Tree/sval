/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

"use strict";

/* import-globals-from ../../sval-panel.js */
/* import-globals-from sval_panel_startup_helpers.js */

const { handWorkspaceTo } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalPanelModel.sys.mjs"
);
const { SvalFavoritesStore } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
);

/**
 * What a launch has to look like: no Firefox tab strip, a workspace that
 * exists without being configured, and nothing asked of anybody.
 *
 * These run against the window the harness opened, which went through
 * `gBrowserInit.onLoad` and so through `SvalPanel.init`, so the strip
 * assertions are about a real startup.
 */

Services.scriptloader.loadSubScript(
  getRootDirectory(gTestPath) + "sval_panel_startup_helpers.js",
  this
);

/**
 * The strip is gone at startup and stays gone through the events that ask
 * Firefox to reconsider it.
 *
 * Opening and closing a tab matters here: `TabBarVisibility.update` runs on
 * both (`tabbrowser.js`), and it is the only thing in Firefox that assigns
 * `TabsToolbar.collapsed` after startup. A window opened later is checked
 * too, because `setToolbarVisibility` persists the attribute through
 * `XULStore` and a second window is where that shows up.
 */
add_task(async function the_tab_strip_is_not_visible() {
  const strip = document.getElementById("TabsToolbar");
  Assert.ok(strip, "the strip's elements still exist — gBrowser needs them");
  Assert.ok(BrowserTestUtils.isHidden(strip), "and none of it is visible");

  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    10_000,
    "a blank tab's load"
  );
  try {
    Assert.ok(
      BrowserTestUtils.isHidden(strip),
      "still not visible after a tab opened"
    );
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
  Assert.ok(
    BrowserTestUtils.isHidden(strip),
    "still not visible after a tab closed"
  );

  const second = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a second window's opening"
  );
  try {
    Assert.ok(
      BrowserTestUtils.isHidden(second.document.getElementById("TabsToolbar")),
      "and a window opened afterwards has no strip either"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(second),
      10_000,
      "the second window closing"
    );
  }
});

/**
 * A private window gets Sval's panel on its private session, and no tab strip
 * (private-windows spec): nothing is restored into it and the profile's
 * engine is not its tree. A Sval window opened while it is open changes
 * nothing about it.
 */
add_task(async function a_private_window_has_the_panel_and_no_tab_strip() {
  const priv = await within(
    BrowserTestUtils.openNewBrowserWindow({ private: true }),
    20_000,
    "the private window's opening"
  );
  try {
    await within(priv.SvalPanel.started, 10_000, "the private panel's startup");
    const strip = priv.document.getElementById("TabsToolbar");
    Assert.ok(BrowserTestUtils.isHidden(strip), "the strip is hidden");
    Assert.ok(
      !priv.document.getElementById("sval-panel-container").hidden,
      "and the panel is shown"
    );
    Assert.equal(priv.SvalPanel.engine.isPrivate, true, "on a private tree");
    Assert.equal(priv.gBrowser.tabs.length, 1, "with nothing restored into it");

    const later = await within(
      BrowserTestUtils.openNewBrowserWindow(),
      20_000,
      "a later window's opening"
    );
    try {
      Assert.ok(
        BrowserTestUtils.isHidden(later.document.getElementById("TabsToolbar")),
        "a sval window opened afterwards has no strip"
      );
      Assert.ok(
        BrowserTestUtils.isHidden(strip),
        "and the private window still has none"
      );
    } finally {
      await within(
        BrowserTestUtils.closeWindow(later),
        10_000,
        "the later window closing"
      );
    }
  } finally {
    await within(
      BrowserTestUtils.closeWindow(priv),
      10_000,
      "the private window closing"
    );
  }
});

/**
 * Hiding the strip does not take the window's own buttons with it.
 *
 * Only a custom titlebar draws them in the toolbox; otherwise the system draws
 * them. They sit in the topmost toolbar: the menu bar where the window draws
 * one (`SvalHeader.showMenuBar`), and on macOS, whose menu bar is native,
 * the toolbar's Window set, which draws the nav-bar's copy (`SvalToolbar`).
 * `browser-shared.css` hides every other copy.
 */
add_task(async function the_window_buttons_are_visible() {
  const top = Services.appinfo.nativeMenubar ? "nav-bar" : "toolbar-menubar";
  const buttons = () =>
    document.querySelector(
      Services.appinfo.nativeMenubar
        ? `.sval-set[data-set="window"] > .titlebar-buttonbox-container`
        : `#${top} > .titlebar-buttonbox-container`
    );
  const check = when => {
    Assert.ok(
      gNavToolbox.hasAttribute("tabs-hidden"),
      `the toolbox knows the strip is hidden ${when}`
    );
    if (CustomTitlebar.enabled) {
      Assert.ok(
        BrowserTestUtils.isVisible(buttons()),
        `the toolbar shows the window buttons ${when}`
      );
      Assert.ok(
        document.getElementById(top).classList.contains("browser-titlebar"),
        `and acts as the titlebar ${when}`
      );
    }
  };

  check("at startup");
  const tab = await within(
    BrowserTestUtils.openNewForegroundTab(gBrowser, "about:blank"),
    10_000,
    "a blank tab's load"
  );
  try {
    check("after a tab opened");
  } finally {
    BrowserTestUtils.removeTab(tab);
  }
  check("after a tab closed");
});

/**
 * A pass one window runs is drawn in every window. They share one engine and
 * one document, so a window whose idle poll lands just after another window's
 * pass runs none of its own and still shows what it brought in.
 */
add_task(async function a_pass_in_one_window_is_drawn_in_the_others() {
  const other = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "the other window's opening"
  );
  try {
    await within(other.SvalPanel.started, 10_000, "the other panel's startup");
    Assert.equal(other.SvalPanel.engine, SvalPanel.engine, "one engine");
    const report = await within(
      SvalPanel.syncNow(),
      10_000,
      "this window's pass"
    );
    Assert.ok(report, "this window ran a pass");
    Assert.equal(
      other.SvalPanel.syncState.lastPass,
      report,
      "which the other window reads too"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(other),
      10_000,
      "the other window closing"
    );
  }
});

/**
 * Sval mounts the panel from its own category hooks (`sval.manifest`), with no
 * patch to Mozilla's window markup or startup code: the container is the first
 * child of `#browser`, and the script has defined `SvalPanel` before the
 * window started it.
 */
add_task(async function the_panel_mounts_from_svals_own_files() {
  const win = await within(
    BrowserTestUtils.openNewBrowserWindow(),
    20_000,
    "a new window's opening"
  );
  try {
    await within(win.SvalPanel.started, 10_000, "its panel's startup");
    const container = win.document.getElementById("sval-panel-container");
    Assert.equal(
      win.document.getElementById("browser").firstElementChild,
      container,
      "the container leads #browser, beside Firefox's sidebar"
    );
  } finally {
    await within(
      BrowserTestUtils.closeWindow(win),
      10_000,
      "the test window closing"
    );
  }
});

/**
 * A device that has configured nothing still has a workspace, and was asked
 * nothing to get it.
 *
 * Two independent things are watched for a question. A window-modal
 * dialog opens a window of its own, which a `domwindowopened` observer
 * catches, and a dialog in the window is in its `gDialogBox`.
 */
add_task(async function a_fresh_profile_gets_a_workspace_unasked() {
  // The default is asserted before the fixture moves it: a workspace that
  // exists at launch and evaporates before the next one does not exist by
  // default.
  Assert.equal(
    SvalLocalSettings.localRoot(),
    PathUtils.profileDir,
    "a profile's workspaces live under sval/ in the profile and survive a restart"
  );
  const profile = await freshProfile();
  Assert.equal(
    profile.settings.sharedFolder,
    null,
    "a fresh profile has configured no folder, which is the state under test"
  );

  const opened = [];
  const observer = {
    observe(subject, topic) {
      if (topic === "domwindowopened") {
        opened.push(subject);
      }
    },
  };
  Services.ww.registerNotification(observer);
  atTaskEnd(() => Services.ww.unregisterNotification(observer));

  const win = await profile.open();
  const panel = win.SvalPanel;
  Assert.deepEqual(
    opened.filter(each => each !== win),
    [],
    "no dialog was opened"
  );
  Assert.ok(!win.gDialogBox.isOpen, "and nothing was asked in the window");

  Assert.ok(panel.engine instanceof SvalEngine, "there is an engine");
  const nodes = (await panel.engine.tree()).nodes;
  const workspaces = Object.entries(nodes).filter(
    ([, node]) => node.kind === "workspace"
  );
  Assert.equal(workspaces.length, 1, "exactly one workspace exists");
  const [id, workspace] = workspaces[0];
  Assert.equal(
    SvalWindowWorkspace.of(win).id,
    id,
    "and it is the one this window files under"
  );
  Assert.strictEqual(
    workspace.content.name,
    "",
    "carrying no name: the document holds only names its owner typed"
  );

  // A window shows one workspace and the panel draws its children (spec
  // §10.7). The workspace's only children are the window's own tabs, so
  // every row is one of them; the switcher above the tree is what names it.
  const filed = new Set(
    Array.from(win.gBrowser.tabs, tab => panel.observer.nodeIdFor(tab))
  );
  const rows = [...panel._els.tree.querySelectorAll(".sval-row")];
  Assert.ok(
    rows.every(row => filed.has(row.dataset.nodeId)),
    "the tree draws nothing but the window's own tabs"
  );
  const placeholder = panel._els.switcher.textContent;
  Assert.ok(placeholder, "the switcher names it under a placeholder");
  Assert.ok(
    !JSON.stringify(nodes).includes(JSON.stringify(placeholder)),
    "which is nowhere in the document"
  );
  Assert.ok(
    !panel._els.switcher.disabled,
    "with one workspace the switcher still works, rather than vanishing and " +
      "leaving no way to reach another"
  );
  Assert.strictEqual(panel._els.tree.hidden, false, "the tree is on screen");
  Assert.ok(
    !panel._els.footer.hidden,
    "and the sync controls are on screen, because there is always somewhere " +
      "sval is reading and writing"
  );
  Assert.ok(
    await within(panel.syncNow(), 10_000, "a sync pass"),
    "a pass runs against the storage location without anyone configuring one"
  );

  // The workspace that exists at launch is still there at the next launch:
  // every window closes, its engine stops, and a new one reads the folder.
  const relaunched = await profile.relaunch();
  Assert.notEqual(relaunched.SvalPanel.engine, panel.engine, "on a new engine");
  Assert.equal(
    SvalWindowWorkspace.of(relaunched).id,
    id,
    "the relaunch shows the same workspace, by its id"
  );
});

/**
 * What a window draws where its page will be: `.browserContainer` paints
 * `--tabpanel-background-color` (`content-area.css`) unless Sval's rule
 * moves it to the box's `::before` (`sval-header.css`).
 *
 * @param {Window} win
 * @returns {{image: string, color: object}}
 */
function pageAreaPaint(win) {
  const box = win.gBrowser.selectedBrowser.closest(".browserContainer");
  let style = win.getComputedStyle(box);
  if (
    style.backgroundImage === "none" &&
    InspectorUtils.colorToRGBA(style.backgroundColor).a === 0
  ) {
    style = win.getComputedStyle(box, "::before");
  }
  return {
    image: style.backgroundImage,
    color: InspectorUtils.colorToRGBA(style.backgroundColor),
  };
}

/**
 * What a window shows of its frame and its panel: whether Firefox's tab
 * strip is drawn, whether the toolbar is the titlebar row, the panel's
 * width and what it holds, the window's colour, and what is drawn where the
 * page will be.
 *
 * @param {Window} win
 * @returns {object}
 */
function windowFrame(win) {
  const doc = win.document;
  const root = doc.documentElement;
  const container = doc.getElementById("sval-panel-container");
  return {
    // A collapsed XUL toolbar is `visibility: collapse`.
    strip: doc
      .getElementById("TabsToolbar")
      .checkVisibility({ visibilityProperty: true }),
    titlebar: win.gNavToolbox.hasAttribute("tabs-hidden"),
    panelWidth: container.getBoundingClientRect().width,
    panel: {
      drawn: !!win.SvalPanel._els,
      rows: container.querySelectorAll(".sval-row").length,
      switcher: win.SvalPanel._els?.switcher.textContent ?? null,
      tint: root.getAttribute("data-sval-tint"),
      // The Workspace lit on the strip, and where the strip has slid to
      // bring it to the middle.
      current:
        container.querySelector(".sval-strip-item[data-current]")?.dataset
          .workspaceId ?? null,
      slid: container.querySelector(".sval-strip-row")?.style.transform ?? null,
      pins: Array.from(
        container.querySelectorAll(".sval-pins:not([hidden]) .sval-pin-slot"),
        el => el.dataset.key
      ),
      openPin:
        container.querySelector(".sval-pin-slot[data-wide]")?.dataset.key ??
        null,
    },
    // The transitions running as the frame is drawn: a window first drawn
    // in its own look has started none on its way there.
    moving: doc
      .getAnimations()
      .filter(a => a.transitionProperty)
      .map(a => `${a.effect?.target?.className}: ${a.transitionProperty}`),
    page: pageAreaPaint(win),
    windowColor: InspectorUtils.colorToRGBA(
      win.getComputedStyle(root).getPropertyValue("--sval-window-color")
    ),
  };
}

/**
 * Whether the private page a `MozAfterPaint` in it painted had its typeface
 * and its mark. Run in the page's process, so it stands alone.
 *
 * @param {Event} event
 * @returns {?boolean} null for a paint of another page, or before the
 *   page's body.
 */
function privatePageWhole(event) {
  const doc = event.target.document ?? event.target;
  if (doc.documentURI !== "about:privatebrowsing" || !doc.body) {
    return null;
  }
  const font = [...doc.fonts].some(
    face =>
      face.family.replace(/"/g, "") === "Outfit" && face.status === "loaded"
  );
  const mark = [...doc.querySelectorAll(".mark img")].find(img =>
    img.checkVisibility()
  );
  return font && !!mark && mark.complete && mark.naturalWidth > 0;
}

/**
 * A check for `BrowserTestUtils.addContentEventListener`, which runs a
 * check from its source alone in the page's process: true for a paint of
 * the private page whole, or for one lacking a part.
 *
 * @param {boolean} whole
 * @returns {Function}
 */
function privatePagePaint(whole) {
  const check = () => {};
  check.toSource = () =>
    `event => (${privatePageWhole.toSource()})(event) === ${whole}`;
  return check;
}

/**
 * Opens a browser window and reads it at its first paint. A private
 * window's page is watched from its first paint too.
 *
 * @param {object} options As `BrowserTestUtils.openNewBrowserWindow` takes.
 * @param {Function} [open] Opens the window, as File › New Window does
 *   unless given.
 * @returns {Promise<{win: Window, first: object, page: ?object}>} `page`,
 *   for a private window, counts the paints of its page that lacked its
 *   typeface or mark, and settles on the first that had both.
 */
async function openReadingFirstPaint(
  options,
  open = () => OpenBrowserWindow(options)
) {
  let paint;
  const painted = new Promise(resolve => (paint = resolve));
  let page = null;
  // The pages the window's first tab went to.
  const firstTab = [];
  // The window as its document starts, so its startup is told apart however
  // early that comes.
  let opening = null;
  // Whether the window's delayed startup, which a window paints before
  // unless it is held hidden, has finished.
  let startedUp = false;
  let watching = true;
  const stopWatching = () => {
    if (watching) {
      watching = false;
      Services.obs.removeObserver(inserted, "document-element-inserted");
    }
  };
  const inserted = doc => {
    if (doc.documentURI !== AppConstants.BROWSER_CHROME_URL) {
      return;
    }
    stopWatching();
    const win = (opening = doc.defaultView);
    win.addEventListener(
      "MozAfterPaint",
      () => paint({ ...windowFrame(win), beforeStartup: !startedUp }),
      { once: true }
    );
    if (!options.private) {
      // Before `gBrowserInit` loads the start page, which its delayed
      // startup does.
      win.addEventListener(
        "load",
        () => {
          const browser = win.gBrowser.selectedBrowser;
          const listener = {
            QueryInterface: ChromeUtils.generateQI([
              "nsIWebProgressListener",
              "nsISupportsWeakReference",
            ]),
            onLocationChange(webProgress, request, location) {
              if (webProgress.isTopLevel) {
                firstTab.push(location.spec);
              }
            },
          };
          browser.addProgressListener(
            listener,
            Ci.nsIWebProgress.NOTIFY_LOCATION
          );
        },
        { once: true }
      );
      return;
    }
    // Before `gBrowserInit` loads the page, which its delayed startup does.
    win.addEventListener(
      "load",
      () => {
        const browser = win.gBrowser.selectedBrowser;
        page = { lacking: 0 };
        const stops = [
          BrowserTestUtils.addContentEventListener(
            browser,
            "MozAfterPaint",
            () => page.lacking++,
            {},
            privatePagePaint(false)
          ),
        ];
        page.whole = new Promise(resolve =>
          stops.push(
            BrowserTestUtils.addContentEventListener(
              browser,
              "MozAfterPaint",
              resolve,
              {},
              privatePagePaint(true)
            )
          )
        );
        atTaskEnd(() => stops.forEach(stop => stop()));
      },
      { once: true }
    );
  };
  Services.obs.addObserver(inserted, "document-element-inserted");
  let win;
  try {
    // Opened as File › New Window opens one. `openNewBrowserWindow` raises
    // the window once its startup has finished, and a raised window shows
    // (`nsFocusManager::WindowRaised`) before its panel has drawn.
    const opened = BrowserTestUtils.domWindowOpenedAndLoaded();
    const started = TestUtils.topicObserved(
      "browser-delayed-startup-finished",
      subject => subject === opening
    ).then(() => (startedUp = true));
    open();
    win = await within(opened, 20_000, "the window's opening");
    await within(started, 20_000, "the window's startup");
  } finally {
    stopWatching();
  }
  const first = await within(painted, 20_000, "the window's first paint");
  return { win, first, page, firstTab };
}

/**
 * A window is first drawn as it stays: no tab strip, the toolbar as its
 * titlebar row, the panel at the width the user gave it and holding its
 * Workspace, and the window's own colour where its page will be, never
 * Firefox's new tab gray or private gradient. A new window with no
 * Workspace free is first drawn with the nameless one it makes, and one
 * opened on the next Workspace down with that Workspace's tabs. A private
 * window's page is first drawn with its typeface and its mark. Each change
 * after the first paint shows on screen as a jump.
 */
add_task(async function a_window_is_first_drawn_in_its_own_frame() {
  await within(SvalPanel.started, 20_000, "this window's panel");
  // A width the user dragged to, away from the stylesheet's default, which
  // the private window reads from this device's settings file.
  const panelWidth = 360;
  SvalPanel._setPanelWidth(panelWidth);
  await within(SvalPanel.settings.flush(), 10_000, "the width's write");
  atTaskEnd(async () => {
    SvalPanel._setPanelWidth(null);
    await within(SvalPanel.settings.flush(), 10_000, "the width's reset");
  });
  // Gecko tells a page of its paints only with this set; the page is the
  // same with it.
  await SpecialPowers.pushPrefEnv({
    set: [["dom.send_after_paint_to_content", true]],
    // The harness opens new windows blank; Sval opens them on the start
    // page.
    clear: [["browser.startup.page"]],
  });

  // A Workspace no window shows, with a tab, for New Window to go to.
  const { engine } = SvalPanel;
  const waiting = crypto.randomUUID();
  await engine.mutate({
    kind: "addWorkspace",
    name: "Waiting",
    id: waiting,
    now: Date.now(),
  });
  await engine.mutate({
    kind: "addTab",
    parent: waiting,
    name: "Waiting tab",
    url: "https://example.com/?waiting",
    id: crypto.randomUUID(),
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(waiting));
  // A second free Workspace, below the first, for a window handed it: one
  // that drew the first free Workspace would show a jump to it.
  const handedOne = crypto.randomUUID();
  await engine.mutate({
    kind: "addWorkspace",
    name: "Handed",
    id: handedOne,
    now: Date.now(),
  });
  atTaskEnd(() => removeWorkspace(handedOne));
  // A pin, which shows in every Workspace, last looked at in the handed
  // one, which a window opened on it lands on, the pin drawn open.
  const store = await within(
    SvalFavoritesStore.startFor(engine),
    10_000,
    "the profile's Favorites"
  );
  const [pin] = await within(
    store.insertTree([], { pins: [{ url: PAGE, title: "A pin" }] }),
    10_000,
    "the pin's write"
  );
  atTaskEnd(() => within(store.unpin(pin), 10_000, "the pin's removal"));
  SvalPanel.settings.setLastPin(handedOne, pin, Date.now());
  // This window's panel reads the tree back, which New Window picks from
  // and a window drawing as it loads reads (`SvalTreeSnapshot`).
  await SvalPanel.refresh();

  for (const [kind, options, open, shows] of [
    [
      "a window on the next Workspace",
      {},
      () => SvalWindowWorkspace.of(window).openWindowOnNext(),
      waiting,
    ],
    [
      "a window handed a Workspace",
      {},
      () => handWorkspaceTo(OpenBrowserWindow(), handedOne),
      handedOne,
    ],
    [
      "a window handed a Workspace, with the strip as the switcher",
      { strip: true },
      () => handWorkspaceTo(OpenBrowserWindow(), handedOne),
      handedOne,
    ],
    ["a new window", {}],
    ["a private window", { private: true }],
  ]) {
    // Settings › Appearance's other switcher, a strip of the Workspaces
    // that lights the current one and slides it to the middle.
    if (options.strip) {
      await SpecialPowers.pushPrefEnv({
        set: [["browser.sval.panel.switcher", "strip"]],
      });
    }
    const { win, first, page, firstTab } = await openReadingFirstPaint(
      { private: options.private },
      open
    );
    try {
      await within(win.SvalPanel.started, 20_000, `${kind}'s panel`);
      const last = windowFrame(win);
      if (shows) {
        Assert.equal(
          SvalWindowWorkspace.of(win).id,
          shows,
          `${kind} shows the Workspace it was opened on`
        );
      }
      if (options.strip) {
        Assert.equal(
          last.panel.current,
          shows,
          `${kind} lights that Workspace on the strip`
        );
      }
      if (shows === handedOne) {
        Assert.equal(
          last.panel.openPin,
          `pin:${pin}`,
          `${kind} lands on the pin last looked at there`
        );
      }
      if (!options.private) {
        Assert.ok(last.panel.pins.length, `${kind} shows the pin`);
      }
      Assert.ok(!last.strip, `${kind} shows no tab strip`);
      Assert.ok(!first.strip, `${kind} is first drawn without the strip`);
      Assert.ok(last.titlebar, `${kind}'s toolbar is its titlebar row`);
      Assert.ok(first.titlebar, `${kind} is first drawn with it there`);
      sameLength(
        last.panelWidth,
        panelWidth,
        `${kind}'s panel is at its width`
      );
      sameLength(
        first.panelWidth,
        last.panelWidth,
        `${kind} is first drawn with its panel at its width`
      );
      Assert.ok(last.panel.drawn, `${kind}'s panel is drawn`);
      // A private window is held hidden until its panel has drawn, but on
      // Linux, where it shows as it loads (`SvalWindow.mount`). Any other
      // window shows as it loads, its panel drawn.
      if (!options.private) {
        Assert.ok(
          first.beforeStartup,
          `${kind} is first drawn as it loads, before its startup ends`
        );
      }
      if (!options.private) {
        // Each Workspace these windows land on has a tab or a pin to show.
        Assert.ok(
          !firstTab.includes(HomePage.get(win)),
          `${kind} shows its Workspace's page without the start page first`
        );
        Assert.deepEqual(
          first.moving,
          [],
          `${kind} is first drawn with nothing on its way to its look`
        );
      }
      if (!options.private || AppConstants.platform != "linux") {
        Assert.deepEqual(
          first.panel,
          last.panel,
          `${kind} is first drawn with its panel holding its Workspace`
        );
      }
      Assert.equal(
        first.page.image,
        "none",
        `${kind} is first drawn with no gradient where its page will be`
      );
      Assert.deepEqual(
        first.page.color,
        first.windowColor,
        `${kind} is first drawn in its own colour where its page will be`
      );
      if (page) {
        await within(page.whole, 10_000, `${kind}'s page drawn whole`);
        Assert.equal(
          page.lacking,
          0,
          `${kind}'s page is first drawn with its typeface and its mark`
        );
      }
    } finally {
      await within(
        BrowserTestUtils.closeWindow(win),
        10_000,
        `${kind} closing`
      );
      if (options.strip) {
        await SpecialPowers.popPrefEnv();
      }
    }
  }
});
