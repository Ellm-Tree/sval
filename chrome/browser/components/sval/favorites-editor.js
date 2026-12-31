/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Manage Favorites, the Favorites editor (favorites editor spec §4): one
 * outline of Favorites with Name and Address columns, many rows selected at
 * once, and every change one write to the Favorites store.
 *
 * The page draws from the store's latest read each time anything changes
 * (`FAVORITES_CHANGED_TOPIC`), and keeps only which rows are selected, open
 * and focused, by guid. Rows are a fixed height and only those in view are
 * drawn, so a long list costs what a short one does.
 *
 * The dialog box turns off the window's menus and keys while it shows
 * (`gDialogBox._updateMenuAndCommandState`), so every key here is the
 * page's own.
 *
 * **Names and addresses are never logged** (Sval `CONTRIBUTING.md` rule 10).
 */

"use strict";

const SvalFavoritesEditorPage = {
  start() {
    const { SvalLog } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalLog.sys.mjs"
    );
    const { textFrom } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalText.sys.mjs"
    );
    const text = textFrom("sval/window.ftl");
    const { SvalFavoritesStore, FAVORITES_CHANGED_TOPIC, FAVORITES_ROOT } =
      ChromeUtils.importESModule(
        "moz-src:///browser/components/sval/SvalFavoritesStore.sys.mjs"
      );
    const { SvalFavorites } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavorites.sys.mjs"
    );
    const { FAVORITE_ICONS_CHANGED_TOPIC } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoriteIcons.sys.mjs"
    );
    const { iconOf } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesView.sys.mjs"
    );
    const { SvalMenu } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalMenu.sys.mjs"
    );
    const { favoriteMenuItems } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesMenu.sys.mjs"
    );
    const { OPEN_IN_ID, openInItems } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesOpenIn.sys.mjs"
    );
    const { MENU_KEYS, keyCapElement, keycap, shortcutText } =
      ChromeUtils.importESModule(
        "moz-src:///browser/components/sval/SvalKeys.sys.mjs"
      );
    const { SvalWindowWorkspace } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalWindowWorkspace.sys.mjs"
    );
    const { SvalLocalSettings } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalLocalSettings.sys.mjs"
    );
    const {
      buildUndoMessage,
      leaveUndoMessage,
      UndoCountdown,
      isUndoKey,
      focusTypesIn,
    } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalUndoMessage.sys.mjs"
    );
    const { AppConstants } = ChromeUtils.importESModule(
      "resource://gre/modules/AppConstants.sys.mjs"
    );
    const Model = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalFavoritesEditorModel.sys.mjs"
    );

    const args = window.arguments[0];
    const doc = document;
    const $ = selector => doc.querySelector(selector);
    const { htmlElement } = ChromeUtils.importESModule(
      "moz-src:///browser/components/sval/SvalDom.sys.mjs"
    );
    const store = SvalFavoritesStore.readyInstance;
    /** The browser window the editor shows in. */
    const browserWindow = window.browsingContext.topChromeWindow;
    /** Whether that window has no saved Workspaces or pins: a private one. */
    const inMemory = !!browserWindow.SvalPanel?.inMemory;
    const settings = inMemory
      ? browserWindow.SvalPanel.settings
      : SvalLocalSettings.openedProfile();
    const isMac = AppConstants.platform === "macosx";
    const accel = event => (isMac ? event.metaKey : event.ctrlKey);

    /** Each row's height, in CSS pixels, which `favorites-editor.css` keeps. */
    const ROW = 32;
    /** Rows drawn past each edge of the view, so a scroll shows no gap. */
    const OVERSCAN = 8;
    /** How long a dragged row hovers on a closed folder before it opens. */
    const OPEN_ON_HOVER_MS = 700;

    const tree = $(".sval-fe-tree");
    const sizer = $(".sval-fe-sizer");
    const search = $(".sval-fe-search");
    const empty = $(".sval-fe-empty");

    const state = {
      rows: [],
      selected: new Set(),
      anchor: null,
      focus: null,
      cut: new Set(),
      query: "",
      renaming: null,
      drag: null,
    };

    // ------------------------------------------------------------ reading

    const isOpen = guid => !!settings?.isFavoriteFolderOpen(guid);
    const setOpen = (guid, open) => {
      if (!settings) {
        return;
      }
      settings.setFavoriteFolderOpen(guid, open);
      settings.saveSoon();
    };
    const openSet = () => {
      const open = new Set();
      for (const row of store.all()) {
        if (row.kind === "folder" && isOpen(row.guid)) {
          open.add(row.guid);
        }
      }
      return open;
    };

    const read = () => {
      state.rows = state.query
        ? Model.searchRows(store, state.query)
        : Model.outlineRows(store, openSet());
      const present = new Set(state.rows.map(row => row.guid));
      for (const guid of [...state.selected]) {
        if (!present.has(guid)) {
          state.selected.delete(guid);
        }
      }
      for (const guid of [...state.cut]) {
        if (!store.get(guid)) {
          state.cut.delete(guid);
        }
      }
      if (state.focus && !present.has(state.focus)) {
        state.focus = state.rows[0]?.guid ?? null;
      }
    };

    const indexOf = guid => state.rows.findIndex(row => row.guid === guid);
    const rowEl = guid =>
      tree.querySelector(`.sval-fe-row[data-guid="${CSS.escape(guid)}"]`);

    /** Whether the focus is on the outline or one of its rows, not a field. */
    const holdsFocus = () => {
      const active = doc.activeElement;
      return (
        active === tree ||
        (tree.contains(active) && active.classList.contains("sval-fe-row"))
      );
    };

    /** Puts the focus on the focused row, or the outline when it has none. */
    const focusOutline = () => {
      const target = (state.focus && rowEl(state.focus)) || tree;
      if (doc.activeElement !== target) {
        target.focus({ preventScroll: true });
      }
    };
    const chosen = () => Model.outermost(store, state.rows, state.selected);

    // ------------------------------------------------------------ drawing

    const rowId = guid => `sval-fe-row-${guid}`;

    const drawRow = (row, i) => {
      const el = htmlElement(doc, "div", {
        attrs: {
          class: "sval-fe-row",
          role: "treeitem",
          // A roving `tabindex`, as the Workspace panel's rows have: the
          // focused row holds the focus, and the rest are a click away.
          tabindex: state.focus === row.guid ? "0" : "-1",
          id: rowId(row.guid),
          "data-guid": row.guid,
          "data-kind": row.kind,
          "aria-level": String(row.depth + 1),
          "aria-selected": String(state.selected.has(row.guid)),
          // Only the rows in view are drawn, so each says where it stands.
          "aria-setsize": String(
            state.query
              ? state.rows.length
              : store.children(row.parentGuid).length
          ),
          "aria-posinset": String(state.query ? i + 1 : row.index + 1),
        },
      });
      el.style.top = `${i * ROW}px`;
      if (state.renaming?.guid !== row.guid && !state.query) {
        el.setAttribute("draggable", "true");
      }
      el.style.setProperty("--depth", row.depth);
      if (row.kind === "folder" && !state.query) {
        el.setAttribute("aria-expanded", String(row.open));
      }
      if (state.focus === row.guid) {
        el.classList.add("sval-fe-focus");
      }
      if (state.cut.has(row.guid)) {
        el.classList.add("sval-fe-cut");
      }
      if (state.drag?.guids.includes(row.guid)) {
        el.classList.add("sval-fe-dragged");
      }
      const name = htmlElement(doc, "div", {
        attrs: { class: "sval-fe-name" },
      });
      if (row.kind === "separator") {
        name.append(
          htmlElement(doc, "hr", { attrs: { class: "sval-fe-separator" } })
        );
        el.append(name);
        return el;
      }
      if (row.kind === "folder" && !state.query) {
        const twisty = htmlElement(doc, "span", {
          attrs: {
            class: "sval-fe-twisty",
            "aria-hidden": "true",
          },
        });
        if (row.empty) {
          twisty.classList.add("sval-fe-twisty-none");
        }
        name.append(twisty);
      }
      const icon = htmlElement(doc, "img", {
        attrs: {
          class: "sval-fe-icon",
          alt: "",
          src:
            row.kind === "folder"
              ? "chrome://global/skin/icons/folder.svg"
              : (iconOf(row.url) ??
                "chrome://global/skin/icons/defaultFavicon.svg"),
        },
      });
      const label = htmlElement(doc, "span", {
        attrs: { class: "sval-fe-label" },
      });
      label.textContent = row.name || row.url || "";
      name.append(icon, label);
      if (row.kind === "folder") {
        const count = htmlElement(doc, "span", {
          attrs: { class: "sval-fe-count" },
        });
        count.textContent = String(store.countIn(row.guid));
        name.append(count);
      }
      const address = htmlElement(doc, "div", {
        attrs: {
          class: "sval-fe-address",
        },
      });
      address.textContent = row.url ?? "";
      el.append(name, address);
      if (state.query) {
        const folder = htmlElement(doc, "div", {
          attrs: {
            class: "sval-fe-folder",
          },
        });
        folder.textContent = row.folder;
        el.append(folder);
      }
      if (state.renaming?.guid === row.guid) {
        const field = htmlElement(doc, "input", {
          attrs: {
            class: "sval-fe-rename",
            type: "text",
            "aria-label": text(
              state.renaming.field === "url"
                ? "favorites-menu-address-field"
                : "favorites-menu-name-field"
            ),
          },
        });
        field.value = state.renaming.value;
        (state.renaming.field === "url" ? address : label).replaceWith(field);
      }
      return el;
    };

    const draw = () => {
      sizer.style.height = `${state.rows.length * ROW}px`;
      const first = Math.max(0, Math.floor(tree.scrollTop / ROW) - OVERSCAN);
      const last = Math.min(
        state.rows.length,
        Math.ceil((tree.scrollTop + tree.clientHeight) / ROW) + OVERSCAN
      );
      const els = [];
      for (let i = first; i < last; i++) {
        els.push(drawRow(state.rows[i], i));
      }
      // The focused row stays drawn wherever it is, so the focus always has
      // a row to be on.
      const focusAt = indexOf(state.focus);
      if (focusAt >= 0 && (focusAt < first || focusAt >= last)) {
        els.push(drawRow(state.rows[focusAt], focusAt));
      }
      // Whether the outline holds the focus before the rows change: a row
      // that goes, deleted or moved out of view, takes the focus with it.
      const hadFocus = holdsFocus();
      const field = tree.querySelector(".sval-fe-rename");
      const typing = field && doc.activeElement === field;
      // A row keeps its element while it is drawn, so what holds one, the
      // focus, a drag or assistive technology, keeps it across a redraw.
      // Two rows keep their content too: the one the user is typing in,
      // whose field would go from under them, and the one a drag started
      // from, without which Gecko has no node to fire the drag's end at.
      const held = new Set();
      if (typing) {
        held.add(field.closest(".sval-fe-row"));
      }
      if (state.drag?.source?.isConnected) {
        held.add(state.drag.source);
      }
      const drawn = new Map(
        [...tree.querySelectorAll(".sval-fe-row")].map(el => [
          el.dataset.guid,
          el,
        ])
      );
      const placed = [];
      for (const fresh of els) {
        const el = drawn.get(fresh.dataset.guid);
        drawn.delete(fresh.dataset.guid);
        if (!el) {
          placed.push(fresh);
          continue;
        }
        for (const { name } of [...el.attributes]) {
          if (name !== "style" && !fresh.hasAttribute(name)) {
            el.removeAttribute(name);
          }
        }
        for (const { name, value } of [...fresh.attributes]) {
          if (name !== "style") {
            el.setAttribute(name, value);
          }
        }
        // The page's policy refuses a `style` attribute set from script, and
        // takes the same declarations through the CSSOM.
        el.style.cssText = fresh.style.cssText;
        if (!held.has(el)) {
          // A row whose content is unchanged keeps its children too, so a
          // press on one still lands inside its row by the time it bubbles.
          if (el.innerHTML !== fresh.innerHTML) {
            el.replaceChildren(...fresh.childNodes);
          }
          placed.push(el);
        }
      }
      for (const el of drawn.values()) {
        if (held.has(el)) {
          el.classList.add("sval-fe-gone");
        } else {
          el.remove();
        }
      }
      // In drawn order, for whatever reads the rows in document order. A row
      // is moved only when the order changed: moving the row a press is on
      // ends the drag Gecko would start from it, and a held row stays where
      // it is, since moving it would take its focus.
      const now = [...tree.querySelectorAll(".sval-fe-row")].filter(
        el => !held.has(el)
      );
      if (
        now.length !== placed.length ||
        now.some((el, i) => el !== placed[i])
      ) {
        sizer.after(...placed);
      }
      // The outline itself takes the focus only when it has no row for it.
      tree.tabIndex = state.focus ? -1 : 0;
      if (hadFocus || holdsFocus()) {
        focusOutline();
      }
      $(".sval-fe-col-folder").hidden = !state.query;
      $(".sval-fe-col-address").hidden = false;
      tree.classList.toggle("sval-fe-searching", !!state.query);
      empty.hidden = !!state.rows.length;
      empty.textContent = text(
        state.query
          ? "favorites-menu-editor-no-matches"
          : "favorites-menu-editor-empty"
      );
      drawDropMark();
      const renaming = tree.querySelector(".sval-fe-rename");
      if (renaming && !typing) {
        renaming.focus();
        renaming.select();
        renaming.addEventListener("keydown", onRenameKey);
        renaming.addEventListener("blur", () => commitRename(), {
          once: true,
        });
      }
    };

    const refresh = () => {
      read();
      draw();
    };

    const scrollIntoView = guid => {
      const at = indexOf(guid);
      if (at < 0) {
        return;
      }
      const top = at * ROW;
      if (top < tree.scrollTop) {
        tree.scrollTop = top;
      } else if (top + ROW > tree.scrollTop + tree.clientHeight) {
        tree.scrollTop = top + ROW - tree.clientHeight;
      }
    };

    // ---------------------------------------------------------- selecting

    const selectOnly = guid => {
      state.selected = new Set(guid ? [guid] : []);
      state.anchor = guid;
      state.focus = guid;
    };

    const selectRange = to => {
      const ids = state.rows.map(row => row.guid);
      const from = ids.indexOf(state.anchor);
      const end = ids.indexOf(to);
      state.selected = new Set(
        from < 0
          ? [to]
          : ids.slice(Math.min(from, end), Math.max(from, end) + 1)
      );
      state.focus = to;
    };

    const moveFocus = (to, event) => {
      const row = state.rows[Math.max(0, Math.min(state.rows.length - 1, to))];
      if (!row) {
        return;
      }
      if (event?.shiftKey) {
        selectRange(row.guid);
      } else {
        selectOnly(row.guid);
      }
      scrollIntoView(row.guid);
      draw();
    };

    const toggleOpen = (row, open = !row.open) => {
      if (row.kind !== "folder" || state.query) {
        return;
      }
      setOpen(row.guid, open);
      if (!open) {
        // A closed folder hides what is selected inside it, so the folder
        // takes the selection's place.
        const inside = [...state.selected].filter(
          guid => guid !== row.guid && store.isWithin(guid, row.guid)
        );
        if (inside.length || store.isWithin(state.focus ?? "", row.guid)) {
          inside.forEach(guid => state.selected.delete(guid));
          state.selected.add(row.guid);
          state.focus = row.guid;
        }
      }
      refresh();
    };

    tree.addEventListener("scroll", () => draw());

    tree.addEventListener("mousedown", event => {
      if (event.button !== 0 || event.target.closest(".sval-fe-rename")) {
        return;
      }
      const el = event.target.closest(".sval-fe-row");
      if (!el) {
        selectOnly(null);
        draw();
        return;
      }
      const guid = el.dataset.guid;
      const row = state.rows[indexOf(guid)];
      if (event.target.closest(".sval-fe-twisty")) {
        toggleOpen(row);
        return;
      }
      if (event.shiftKey) {
        selectRange(guid);
      } else if (accel(event)) {
        if (state.selected.has(guid)) {
          state.selected.delete(guid);
        } else {
          state.selected.add(guid);
        }
        state.anchor = guid;
        state.focus = guid;
      } else if (!state.selected.has(guid)) {
        // A press on a selected row keeps the selection, so a drag carries
        // all of it; the click that follows without a drag narrows it.
        selectOnly(guid);
      } else {
        state.focus = guid;
        state.pressedSelected = guid;
      }
      draw();
    });

    tree.addEventListener("click", event => {
      const guid = state.pressedSelected;
      state.pressedSelected = null;
      if (
        guid &&
        !event.shiftKey &&
        !accel(event) &&
        event.target.closest(".sval-fe-row")?.dataset.guid === guid
      ) {
        selectOnly(guid);
        draw();
      }
    });

    tree.addEventListener("dblclick", event => {
      const el = event.target.closest(".sval-fe-row");
      if (!el || event.target.closest(".sval-fe-twisty, .sval-fe-rename")) {
        return;
      }
      const row = state.rows[indexOf(el.dataset.guid)];
      if (row?.kind === "folder" && !state.query) {
        toggleOpen(row);
        return;
      }
      openChosen([el.dataset.guid]);
    });

    // ------------------------------------------------------------ changes

    /**
     * Runs a change, and logs one the store refused or failed.
     *
     * @param {string} what Names the change in the log.
     * @param {Function} change
     * @returns {Promise<*>} What `change` answered, or undefined.
     */
    const run = async (what, change) => {
      try {
        return await change();
      } catch (err) {
        SvalLog.error(
          `favorites editor: ${what} failed: ${SvalLog.errorName(err)}`
        );
        return undefined;
      }
    };

    const openChosen = guids => {
      if (!Model.favoritesToOpen(store, guids).length) {
        return;
      }
      closeThen({ open: guids });
    };

    let undoMessage = null;
    const showUndo = message => {
      undoMessage?.countdown.stop();
      const host = $(".sval-fe-undo-host");
      const { el, undoButton, dismissButton, ring } = buildUndoMessage(
        (tag, attrs) => htmlElement(doc, tag, { attrs }),
        {
          text: message,
        }
      );
      const countdown = new UndoCountdown({
        ring,
        reducedMotion: window.matchMedia("(prefers-reduced-motion: reduce)")
          .matches,
        onEnd: () => hideUndo(),
      });
      for (const [type, held] of [
        ["mouseenter", true],
        ["mouseleave", false],
      ]) {
        el.addEventListener(type, () => countdown.hold("hover", held));
      }
      el.addEventListener("focusin", () => countdown.hold("focus", true));
      el.addEventListener("focusout", () => countdown.hold("focus", false));
      undoButton.addEventListener("click", () => {
        undo();
      });
      dismissButton.addEventListener("click", () => hideUndo());
      host.replaceChildren(el);
      undoMessage = { el, countdown };
    };
    const hideUndo = ({ undone = false } = {}) => {
      if (undoMessage) {
        undoMessage.countdown.stop();
        leaveUndoMessage(undoMessage.el, { undone });
        undoMessage = null;
      }
    };

    const deleteChosen = async () => {
      const guids = chosen();
      if (!guids.length) {
        return;
      }
      const at = indexOf(guids[0]);
      const counts = { favorite: 0, folder: 0, separator: 0 };
      for (const guid of guids) {
        counts[store.get(guid)?.kind] += 1;
      }
      await run("delete", () => SvalFavorites.deleteMany(guids));
      read();
      const next = state.rows[Math.min(at, state.rows.length - 1)];
      selectOnly(next?.guid ?? null);
      draw();
      // One message for each mix of kinds, since the sentence lists them.
      const kinds = ["favorite", "folder", "separator"].filter(
        kind => counts[kind]
      );
      showUndo(
        text(`favorites-menu-editor-deleted-${kinds.join("-")}`, {
          favorites: counts.favorite,
          folders: counts.folder,
          separators: counts.separator,
        })
      );
    };

    const undo = () =>
      run("undo", async () => {
        hideUndo({ undone: true });
        await SvalFavorites.undo();
      });
    const redo = () =>
      run("redo", async () => {
        hideUndo();
        await SvalFavorites.redo();
      });

    const newFolder = async () => {
      if (state.query) {
        clearSearch();
      }
      const moving = chosen();
      const place = Model.insertPlace(state.rows, moving[0] ?? state.focus);
      const guid = await run("new folder", () =>
        SvalFavorites.newFolderWith(
          place.parentGuid,
          text("favorites-menu-editor-new-folder-name"),
          place.index,
          moving
        )
      );
      if (!guid) {
        return;
      }
      if (place.parentGuid !== FAVORITES_ROOT) {
        setOpen(place.parentGuid, true);
      }
      if (moving.length) {
        setOpen(guid, true);
      }
      read();
      selectOnly(guid);
      scrollIntoView(guid);
      startRename(guid, "name");
    };

    const sortByName = guid =>
      run("sort", () => SvalFavorites.sortByName(guid));

    // ------------------------------------------------------------ rename

    const startRename = (guid, field) => {
      const row = store.get(guid);
      if (
        !row ||
        row.refused ||
        row.kind === "separator" ||
        (field === "url" && !row.url)
      ) {
        return;
      }
      state.renaming = {
        guid,
        field,
        value: field === "url" ? row.url : row.name,
      };
      scrollIntoView(guid);
      draw();
    };

    const commitRename = async (save = true) => {
      const renaming = state.renaming;
      if (!renaming) {
        return;
      }
      const field = tree.querySelector(".sval-fe-rename");
      const value = field?.value.trim() ?? "";
      state.renaming = null;
      // Return or Escape gives the outline its focus back before anything
      // redraws, since a row whose field has the focus keeps its field
      // (`draw`). A click elsewhere has already taken the focus.
      if (field && doc.activeElement === field) {
        focusOutline();
      }
      if (save && value && value !== renaming.value) {
        if (renaming.field === "url") {
          const url = SvalFavorites.addressOf(value);
          if (url) {
            await run("edit address", () =>
              SvalFavorites.setAddress(renaming.guid, url)
            );
          }
        } else {
          await run("rename", () => SvalFavorites.rename(renaming.guid, value));
        }
      }
      refresh();
    };

    function onRenameKey(event) {
      if (event.key === "Enter") {
        event.preventDefault();
        event.stopPropagation();
        commitRename();
      } else if (event.key === "Escape") {
        // Escape cancels the rename and leaves the dialog open.
        event.preventDefault();
        event.stopPropagation();
        commitRename(false);
      }
    }

    // ---------------------------------------------------------- clipboard

    const copyChosen = () =>
      SvalFavorites.copyAddresses(Model.favoritesToOpen(store, chosen()));

    const clipboardLinks = () => {
      for (const [flavor, mozUrl] of [
        ["text/x-moz-url", true],
        ["text/plain", false],
      ]) {
        const trans = Cc["@mozilla.org/widget/transferable;1"].createInstance(
          Ci.nsITransferable
        );
        trans.init(null);
        trans.addDataFlavor(flavor);
        try {
          Services.clipboard.getData(
            trans,
            Services.clipboard.kGlobalClipboard,
            null
          );
          const data = {};
          trans.getTransferData(flavor, data);
          const string = data.value?.QueryInterface(Ci.nsISupportsString).data;
          if (string) {
            return Model.linksFromText(string, mozUrl);
          }
        } catch {
          // The clipboard holds no text of this flavor.
        }
      }
      return [];
    };

    const paste = async () => {
      if (state.query) {
        return;
      }
      const place = Model.insertPlace(state.rows, state.focus);
      if (state.cut.size) {
        const guids = Model.outermost(
          store,
          [...store.all()].map(row => ({ guid: row.guid })),
          state.cut
        );
        state.cut.clear();
        if (Model.dropsIntoItself(store, guids, place)) {
          draw();
          return;
        }
        await run("paste", () =>
          SvalFavorites.moveMany(guids, place.parentGuid, place.index)
        );
        read();
        state.selected = new Set(guids);
        state.focus = guids[0];
        draw();
        return;
      }
      const links = clipboardLinks()
        .map(link => ({ ...link, url: SvalFavorites.addressOf(link.url) }))
        .filter(link => link.url);
      if (!links.length) {
        return;
      }
      const guids = await run("paste", () =>
        SvalFavorites.addAll(links, place.parentGuid, place.index)
      );
      read();
      state.selected = new Set(guids ?? []);
      state.focus = guids?.[0] ?? state.focus;
      draw();
    };

    // ---------------------------------------------------------- the menu

    /**
     * The chosen rows' moves along their folder, for Move Up, Move Down and
     * their keys: only when every one of them is in the same folder.
     *
     * @param {number} by -1 or 1.
     * @returns {{guids: string[], parentGuid: string, index: number}|null}
     */
    const stepOf = by => {
      const guids = chosen();
      const rows = guids.map(g => store.get(g));
      const parentGuid = rows[0]?.parentGuid;
      if (!rows.length || rows.some(r => r?.parentGuid !== parentGuid)) {
        return null;
      }
      const at = rows.map(r => r.index);
      const first = Math.min(...at);
      const last = Math.max(...at);
      const count = store.children(parentGuid).length;
      if (by < 0 ? first === 0 : last === count - 1) {
        return null;
      }
      // The index counts the moved rows where they are (`moveMany`).
      return { guids, parentGuid, index: by < 0 ? first - 1 : last + 2 };
    };
    const step = by => {
      const move = stepOf(by);
      if (move) {
        run("move", () =>
          SvalFavorites.moveMany(move.guids, move.parentGuid, move.index)
        );
      }
    };

    /**
     * Closes the editor and hands `after` to `SvalFavoritesEditor`, which
     * runs it once the window's dialog box is free for any question it asks.
     *
     * @param {object} after
     */
    const closeThen = after => {
      args.after = after;
      window.close();
    };

    const menu = SvalMenu.create(doc, {
      name: "sval-fe-menu",
      build: () => {
        const guids = chosen();
        const rows = guids.map(g => store.get(g)).filter(Boolean);
        const kinds = new Set(rows.map(r => r.kind));
        const one = rows.length === 1;
        const folder = kinds.has("folder");
        const favorite = one && kinds.has("favorite");
        const searching = !!state.query;
        const openable = !!Model.favoritesToOpen(store, guids).length;
        const bookmarklet =
          favorite && SvalFavorites.isBookmarklet(rows[0].url);
        // Another device's address that no device opens can only be
        // deleted, as in the Favorites menu.
        if (rows.length && rows.every(r => r.refused)) {
          return [{ id: "delete", label: text("favorites-menu-delete") }];
        }
        const show = {
          undo: SvalFavorites.canUndo(),
          redo: SvalFavorites.canRedo(),
          open: openable && !folder,
          openIn: openable && !inMemory,
          openWindow: favorite && !bookmarklet,
          openPrivate: favorite && !bookmarklet,
          openAll: openable && folder,
          pinHome: one && !inMemory && !kinds.has("separator") && !bookmarklet,
          pinHere: one && !inMemory && !kinds.has("separator") && !bookmarklet,
          rename: one && !kinds.has("separator"),
          editAddress: favorite,
          delete: !!rows.length,
          cut: !!rows.length && !searching,
          copy: openable,
          paste: !searching,
          moveTo: !!rows.length,
          moveUp: !searching && !!stepOf(-1),
          moveDown: !searching && !!stepOf(1),
          sortByName: one && folder && !searching,
          newFolder: !searching,
          newSeparator: !searching,
          export: !inMemory,
        };
        return favoriteMenuItems((id, label) => {
          if (!(id in show)) {
            // Only the Favorites menu shows pins and Manage Favorites.
            return null;
          }
          const item = { id, label, hidden: !show[id] };
          switch (id) {
            case "openIn":
              item.fill = () => openInItems(browserWindow);
              break;
            case "moveTo":
              item.fill = () =>
                store.folders().map(f => ({
                  id: "moveInto",
                  label: f.title,
                  data: f.guid,
                  disabled: Model.dropsIntoItself(store, guids, {
                    parentGuid: f.guid,
                  }),
                  attributes: { style: `--sval-depth: ${f.depth}` },
                }));
              break;
            case "moveUp":
            case "moveDown":
              // The dialog's page holds no `<key>`, so the key is spelled.
              item.acceltext = shortcutText(MENU_KEYS[id]);
              break;
          }
          return item;
        });
      },
      onCommand: (id, data) => {
        const guids = chosen();
        switch (id) {
          case "undo":
            return undo();
          case "redo":
            return redo();
          case "open":
          case "openAll":
            return openChosen(guids);
          case OPEN_IN_ID:
            return closeThen({ openIn: data, guids });
          case "openWindow":
            return closeThen({ open: guids, where: "window" });
          case "openPrivate":
            return closeThen({ open: guids, where: "private" });
          case "pinHome":
            return run("pin", () => store.pin(guids[0]));
          case "pinHere":
            return run("pin", () =>
              store.pin(guids[0], {
                scope: [SvalWindowWorkspace.of(browserWindow).id],
              })
            );
          case "rename":
            return startRename(guids[0], "name");
          case "editAddress":
            return startRename(guids[0], "url");
          case "delete":
            return deleteChosen();
          case "cut":
            state.cut = new Set(guids);
            copyChosen();
            return draw();
          case "copy":
            return copyChosen();
          case "paste":
            return paste();
          case "moveInto":
            return run("move", () => SvalFavorites.moveMany(guids, data));
          case "moveUp":
            return step(-1);
          case "moveDown":
            return step(1);
          case "sortByName":
            return sortByName(guids[0]);
          case "newFolder":
            return newFolder();
          case "newSeparator": {
            const place = Model.insertPlace(state.rows, state.focus);
            return run("new separator", () =>
              SvalFavorites.newSeparator(place.parentGuid, place.index)
            );
          }
          case "export":
            return closeThen({ export: true });
        }
        return undefined;
      },
    });

    tree.addEventListener("contextmenu", event => {
      event.preventDefault();
      const el = event.target.closest(".sval-fe-row");
      if (el && !state.selected.has(el.dataset.guid)) {
        selectOnly(el.dataset.guid);
        draw();
      }
      const anchor =
        (state.focus && rowEl(state.focus)) || tree.firstElementChild;
      menu.openAt(event, anchor);
    });

    // ------------------------------------------------------------ keys

    tree.addEventListener("keydown", event => {
      // The rename field's keys are the field's own.
      if (event.target.closest?.(".sval-fe-rename")) {
        return;
      }
      const at = indexOf(state.focus);
      const row = state.rows[at];
      const page = Math.max(1, Math.floor(tree.clientHeight / ROW) - 1);
      if (
        event.altKey &&
        !accel(event) &&
        !event.shiftKey &&
        (event.key === "ArrowUp" || event.key === "ArrowDown")
      ) {
        // The panel's Move Up and Move Down keys (`MENU_KEYS`).
        event.preventDefault();
        event.stopPropagation();
        if (!state.query) {
          step(event.key === "ArrowUp" ? -1 : 1);
        }
        return;
      }
      let handled = true;
      switch (event.key) {
        case "ArrowDown":
          moveFocus(at < 0 ? 0 : at + 1, event);
          break;
        case "ArrowUp":
          moveFocus(at < 0 ? 0 : at - 1, event);
          break;
        case "PageDown":
          moveFocus(at + page, event);
          break;
        case "PageUp":
          moveFocus(at - page, event);
          break;
        case "Home":
          moveFocus(0, event);
          break;
        case "End":
          moveFocus(state.rows.length - 1, event);
          break;
        case "ArrowRight":
          if (row?.kind === "folder" && !row.open && !state.query) {
            toggleOpen(row, true);
          } else if (row?.open) {
            moveFocus(at + 1);
          }
          break;
        case "ArrowLeft":
          if (row?.open) {
            toggleOpen(row, false);
          } else if (row && row.parentGuid !== FAVORITES_ROOT) {
            moveFocus(indexOf(row.parentGuid));
          }
          break;
        case "Enter":
          openChosen(chosen());
          break;
        case "F2":
          if (row) {
            startRename(row.guid, "name");
          }
          break;
        case "Delete":
        case "Backspace":
          deleteChosen();
          break;
        case " ":
          if (row && accel(event)) {
            if (state.selected.has(row.guid)) {
              state.selected.delete(row.guid);
            } else {
              state.selected.add(row.guid);
            }
            draw();
          } else {
            handled = false;
          }
          break;
        case "ContextMenu":
          menu.openAt(null, rowEl(state.focus) ?? tree);
          break;
        default:
          handled = false;
      }
      if (!handled && event.key === "F10" && event.shiftKey) {
        menu.openAt(null, rowEl(state.focus) ?? tree);
        handled = true;
      }
      if (!handled && accel(event) && !event.altKey) {
        handled = true;
        switch (event.key.toLowerCase()) {
          case "a":
            state.selected = new Set(state.rows.map(r => r.guid));
            draw();
            break;
          case "x":
            if (!state.query) {
              state.cut = new Set(chosen());
              copyChosen();
              draw();
            }
            break;
          case "c":
            copyChosen();
            break;
          case "v":
            paste();
            break;
          default:
            handled = false;
        }
      }
      if (handled) {
        event.preventDefault();
        event.stopPropagation();
      }
    });

    // Undo and Redo answer anywhere in the dialog but a field, whose own
    // typing they take back first.
    window.addEventListener("keydown", event => {
      if (event.defaultPrevented || focusTypesIn(doc)) {
        return;
      }
      const redoKey =
        accel(event) &&
        !event.altKey &&
        ((event.key.toLowerCase() === "z" && event.shiftKey) ||
          (!isMac && event.key.toLowerCase() === "y" && !event.shiftKey));
      if (isUndoKey(event)) {
        event.preventDefault();
        undo();
      } else if (redoKey) {
        event.preventDefault();
        redo();
      }
    });

    // ------------------------------------------------------------ search

    const clearSearch = () => {
      search.value = "";
      state.query = "";
      refresh();
    };
    search.addEventListener("input", () => {
      state.query = search.value.trim();
      state.cut.clear();
      refresh();
    });
    search.addEventListener("keydown", event => {
      if (event.key === "ArrowDown" && state.rows.length) {
        event.preventDefault();
        moveFocus(0);
        focusOutline();
      } else if (event.key === "Escape" && search.value) {
        // Escape empties the search and leaves the dialog open.
        event.preventDefault();
        clearSearch();
      }
    });

    // -------------------------------------------------------------- drag

    const DRAG_TYPE = "application/x-sval-favorites";
    let hoverTimer = null;

    const clearHover = () => {
      clearTimeout(hoverTimer);
      hoverTimer = null;
    };

    function drawDropMark() {
      tree.querySelector(".sval-fe-drop-line")?.remove();
      for (const el of tree.querySelectorAll(".sval-fe-drop-into")) {
        el.classList.remove("sval-fe-drop-into");
      }
      const place = state.drag?.place;
      if (!place) {
        return;
      }
      if (place.zone === "into") {
        rowEl(place.guid)?.classList.add("sval-fe-drop-into");
        return;
      }
      const at = indexOf(place.guid) + (place.zone === "after" ? 1 : 0);
      const line = htmlElement(doc, "div", {
        attrs: {
          class: "sval-fe-drop-line",
          "aria-hidden": "true",
        },
      });
      line.style.top = `${at * ROW}px`;
      line.style.setProperty("--depth", place.depth);
      sizer.after(line);
    }

    tree.addEventListener("dragstart", event => {
      const el = event.target.closest?.(".sval-fe-row");
      if (!el || state.query) {
        event.preventDefault();
        return;
      }
      if (!state.selected.has(el.dataset.guid)) {
        selectOnly(el.dataset.guid);
      }
      state.pressedSelected = null;
      const guids = chosen();
      state.drag = { guids, place: null, hover: null, source: el };
      const rows = Model.favoritesToOpen(store, guids);
      event.dataTransfer.setData(DRAG_TYPE, guids.join("\n"));
      if (rows.length) {
        event.dataTransfer.setData(
          "text/x-moz-url",
          rows.map(row => `${row.url}\n${row.name}`).join("\n")
        );
        event.dataTransfer.setData(
          "text/plain",
          rows.map(row => row.url).join("\n")
        );
      }
      event.dataTransfer.effectAllowed = "copyMove";
      // The source row stays drawn (`draw`), so the drag keeps its node.
      draw();
    });

    tree.addEventListener("dragover", event => {
      if (!state.drag) {
        return;
      }
      const rect = tree.getBoundingClientRect();
      // Near an edge the outline scrolls, so a drop can reach any row.
      const edge = ROW;
      if (event.clientY < rect.top + edge) {
        tree.scrollTop -= ROW / 2;
      } else if (event.clientY > rect.bottom - edge) {
        tree.scrollTop += ROW / 2;
      }
      const y = event.clientY - rect.top + tree.scrollTop;
      const at = Math.min(state.rows.length - 1, Math.floor(y / ROW));
      const row = state.rows[at];
      let place = null;
      if (row) {
        const within = y - at * ROW;
        let zone = within < ROW / 2 ? "before" : "after";
        if (
          row.kind === "folder" &&
          within > ROW / 4 &&
          within < (3 * ROW) / 4
        ) {
          zone = "into";
        }
        const target = Model.dropPlace(state.rows, at, zone);
        if (
          target &&
          !Model.dropsIntoItself(store, state.drag.guids, target) &&
          !(zone === "into" && state.drag.guids.includes(row.guid))
        ) {
          place = { ...target, guid: row.guid, zone };
        }
        if (zone === "into" && !row.open && row.kind === "folder") {
          if (state.drag.hover !== row.guid) {
            clearHover();
            state.drag.hover = row.guid;
            hoverTimer = setTimeout(() => {
              if (state.drag?.hover === row.guid) {
                toggleOpen(row, true);
              }
            }, OPEN_ON_HOVER_MS);
          }
        } else {
          clearHover();
          if (state.drag) {
            state.drag.hover = null;
          }
        }
      }
      state.drag.place = place;
      if (place) {
        event.preventDefault();
        event.dataTransfer.dropEffect = "move";
      }
      drawDropMark();
    });

    tree.addEventListener("dragleave", event => {
      if (state.drag && !tree.contains(event.relatedTarget)) {
        state.drag.place = null;
        clearHover();
        drawDropMark();
      }
    });

    tree.addEventListener("drop", async event => {
      event.preventDefault();
      const drag = state.drag;
      clearHover();
      if (!drag?.place) {
        return;
      }
      const place = drag.place;
      const { parentGuid, index } = place;
      // The drag ends at `dragend`, which needs its source row kept drawn.
      drag.place = null;
      // The drop lands on the store's read as it is now, which a pass from
      // another device may have changed since the drag began.
      if (
        store.get(parentGuid)?.kind === "folder" &&
        !Model.dropsIntoItself(store, drag.guids, place)
      ) {
        await run("move", () =>
          SvalFavorites.moveMany(drag.guids, parentGuid, index)
        );
        if (parentGuid !== FAVORITES_ROOT) {
          setOpen(parentGuid, true);
        }
      }
      refresh();
    });

    tree.addEventListener("dragend", () => {
      clearHover();
      state.drag = null;
      refresh();
    });

    // ------------------------------------------------------------ start

    const observer = {
      observe() {
        refresh();
      },
    };
    Services.obs.addObserver(observer, FAVORITES_CHANGED_TOPIC);
    Services.obs.addObserver(observer, FAVORITE_ICONS_CHANGED_TOPIC);
    window.addEventListener(
      "unload",
      () => {
        Services.obs.removeObserver(observer, FAVORITES_CHANGED_TOPIC);
        Services.obs.removeObserver(observer, FAVORITE_ICONS_CHANGED_TOPIC);
        undoMessage?.countdown.stop();
      },
      { once: true }
    );

    $(".sval-fe-new-folder").addEventListener("click", () => newFolder());

    // The keys the outline answers, spelled as the platform spells them,
    // for the eye alone: a screen reader meets them on the outline and in
    // the menu.
    $(".sval-fe-keys").replaceChildren(
      ...[
        [
          shortcutText({ keycode: "VK_RETURN" }),
          "favorites-menu-editor-key-open",
        ],
        [
          shortcutText({ keycode: "VK_F2" }),
          "favorites-menu-editor-key-rename",
        ],
        // The key each platform's keyboard labels for deleting.
        [
          keycap(isMac ? "VK_BACK" : "VK_DELETE"),
          "favorites-menu-editor-key-delete",
        ],
        // The arrows as arrows, which every platform's keys show.
        [
          [
            shortcutText({ modifiers: MENU_KEYS.moveUp.modifiers, key: "↑" }),
            shortcutText({ modifiers: MENU_KEYS.moveDown.modifiers, key: "↓" }),
          ],
          "favorites-menu-editor-key-move",
        ],
        [
          shortcutText({ modifiers: "accel", key: "Z" }),
          "favorites-menu-editor-key-undo",
        ],
        [
          shortcutText({ keycode: "VK_ESCAPE" }),
          "favorites-menu-editor-key-close",
        ],
      ].map(([keys, does]) => {
        const pair = htmlElement(doc, "span", {
          attrs: { class: "sval-fe-key" },
        });
        for (const key of [keys].flat()) {
          pair.append(keyCapElement(doc, key));
        }
        const label = htmlElement(doc, "span");
        label.textContent = text(does);
        pair.append(label);
        return pair;
      })
    );
    $(".sval-fe-form").addEventListener("submit", event => {
      event.preventDefault();
      window.close();
    });

    // The dialog takes the size `SvalFavoritesEditor` worked out from the
    // window. `SubDialog` sizes the box to the page's root as the page
    // loads, so the root is fixed at that height first, as the import page
    // fixes its own (`import.css`, `data-sized`).
    // Held to the window's height only once `SubDialog` has sized the box
    // (`sval-dialog`'s `fitted`): before then the frame is no height at all.
    const root = doc.documentElement;
    root.style.setProperty("--sval-fe-width", `${args.width}px`);
    root.style.setProperty("--sval-fe-height", `${args.height}px`);
    root.style.height = `${args.height}px`;
    const card = $(".sval-fe");
    const sized = () => {
      if (card.hasAttribute("fitted")) {
        root.toggleAttribute("data-sized", true);
        fitted.disconnect();
        draw();
      }
    };
    const fitted = new MutationObserver(sized);
    fitted.observe(card, { attributes: true, attributeFilter: ["fitted"] });
    sized();
    settings?.forgetGoneFavoriteFolders(
      guid => store.get(guid)?.kind === "folder"
    );

    if (args.select && store.get(args.select)) {
      for (
        let guid = store.get(args.select).parentGuid;
        guid && guid !== FAVORITES_ROOT;
        guid = store.get(guid)?.parentGuid
      ) {
        setOpen(guid, true);
      }
    }
    read();
    if (args.select && indexOf(args.select) >= 0) {
      selectOnly(args.select);
    } else {
      state.focus = state.rows[0]?.guid ?? null;
    }
    draw();
    focusOutline();
    // The tree has its height once the dialog is laid out.
    requestAnimationFrame(() => {
      if (state.focus) {
        const at = indexOf(state.focus);
        tree.scrollTop = Math.max(0, at * ROW - tree.clientHeight / 2);
      }
      draw();
    });
  },
};

if (document.readyState === "loading") {
  document.addEventListener(
    "DOMContentLoaded",
    () => SvalFavoritesEditorPage.start(),
    { once: true }
  );
} else {
  SvalFavoritesEditorPage.start();
}
