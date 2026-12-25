/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * What the address field shows while it is not focused: the site's host,
 * and the tail after it that {@link DISPLAY_PREF} asks for, or the name of
 * the extension whose page it is, in a label
 * drawn over the field with the Launcher's key. The field keeps the full
 * address, so screen readers, copy and editing all see it; the label is
 * `aria-hidden`, and `sval-toolbar.css` hides the field's text under it.
 */

import { SvalScope } from "moz-src:///browser/components/sval/SvalScope.sys.mjs";

const lazy = {};
ChromeUtils.defineESModuleGetters(lazy, {
  keyCapElement: "moz-src:///browser/components/sval/SvalKeys.sys.mjs",
  SvalTabBrowser: "moz-src:///browser/components/sval/SvalTabBrowser.sys.mjs",
  launcherKeyText: "moz-src:///browser/components/sval/SvalLauncher.sys.mjs",
});

const HTML_NS = "http://www.w3.org/1999/xhtml";

/** How much of the address shows: "domain", "path" or "full". */
export const DISPLAY_PREF = "browser.sval.urlbar.display";
/** The Launcher's key in the label, which `SvalLauncher` writes. */
export const URLBAR_KEY_ID = "sval-urlbar-key";

/**
 * The host the address bar shows while it is not focused, or "" to show the
 * full address. Only web pages are shortened; a leading `www.` is dropped.
 *
 * @param {nsIURI} uri
 * @returns {string}
 */
export function displayDomain(uri) {
  if (!uri || !(uri.schemeIs("https") || uri.schemeIs("http"))) {
    return "";
  }
  try {
    return uri.displayHost.replace(/^www\./, "");
  } catch {
    return "";
  }
}

/**
 * What the address bar shows for an extension's page while it is not focused,
 * in place of an address that is only an id. An extension chooses its own
 * name, a site's among them, so the name never stands alone.
 *
 * @param {nsIURI} uri
 * @returns {string} "" for any other page.
 */
export function displayExtension(uri) {
  const name =
    uri?.schemeIs("moz-extension") && WebExtensionPolicy.getByURI(uri)?.name;
  // Format and control characters could turn the text round.
  return name ? `Extension - ${name.replace(/[\p{Cc}\p{Cf}]/gu, "")}` : "";
}

/**
 * What the title of a window with no address bar, such as an extension's
 * popup, starts with: whose page it shows. A page chooses its own title, so
 * without this one could pass for another's.
 *
 * @param {Window} win A browser window.
 * @param {nsIURI} uri The page's address.
 * @returns {string} "" in a window that shows its page's address.
 */
export function titleOrigin(win, uri) {
  if (!uri || win.locationbar.visible) {
    return "";
  }
  try {
    uri = Services.io.createExposableURI(uri);
  } catch {}
  return (
    displayExtension(uri) || (uri.schemeIs("about") ? uri.spec : uri.prePath)
  );
}

/**
 * What the address bar shows of a web page's address after its host, while
 * the field is not focused: for `DISPLAY_PREF`'s "path" the path alone, for
 * "full" the rest of the address. A bare root is "".
 *
 * A site that routes inside the fragment, as the Azure portal and Gmail do,
 * has the bare root for its path, and its page's own path follows the `#`.
 * So "path" shows a fragment holding a `/` after a bare root, up to the
 * fragment's own `?`. An anchor such as `#top` holds none and stays hidden.
 *
 * `decoded` is the address as the field holds it (`UrlbarInput`'s
 * `untrimmedValue`), which Firefox's `losslessDecodeURI` makes from the
 * exposable URI. That decoding keeps `%23` and `%3F` encoded, so the first
 * `#` and `?` in it start the fragment and the query.
 *
 * @param {nsIURI} uri The page's exposable URI.
 * @param {string} decoded The field's address.
 * @param {"path"|"full"} mode
 * @returns {string}
 */
export function addressTail(uri, decoded, mode) {
  let prefix;
  try {
    prefix = `${uri.scheme}://${uri.displayHostPort}`;
  } catch {
    return "";
  }
  if (!decoded.startsWith(prefix)) {
    return "";
  }
  let tail = decoded.slice(prefix.length);
  if (mode === "path") {
    const path = tail.split(/[?#]/)[0];
    const hash = tail.indexOf("#");
    const route = hash < 0 ? "" : tail.slice(hash + 1).split("?")[0];
    tail = path === "/" && route.includes("/") ? `/#${route}` : path;
  }
  return tail === "/" ? "" : tail;
}

/**
 * Splits an address's tail into the pieces the address bar drops from the
 * left when it runs out of room, each starting at a `/`, `?`, `&` or `#`.
 *
 * @param {string} tail
 * @returns {string[]}
 */
export function tailChunks(tail) {
  return tail.split(/(?=[/?&#])/).filter(Boolean);
}

/**
 * Fits a shortened address into its label, whose host, tail and key cap are
 * a row the label clips. The key cap goes first, then whole pieces of the
 * tail from its left, down to no tail at all: a piece is never cut.
 *
 * @param {{label: Element, tail: Element, key: ?Element}} parts
 * @param {string[]} chunks The tail's pieces ({@link tailChunks}).
 */
export function fitAddress({ label, tail, key }, chunks) {
  // Each read after a write lays the window out again.
  const fits = text => {
    tail.textContent = text;
    return (
      tail.scrollWidth <= tail.clientWidth &&
      label.scrollWidth <= label.clientWidth
    );
  };
  const whole = chunks.join("");
  if (key) {
    key.hidden = !key.textContent;
    if (!key.hidden) {
      if (fits(whole)) {
        return;
      }
      key.hidden = true;
    }
  }
  if (fits(whole)) {
    return;
  }
  // Cut `i` drops the first `i` pieces; the last drops them all. Each cut
  // is narrower than the one before, so halving finds the first that fits.
  const cut = i =>
    i < chunks.length ? "\u2026" + chunks.slice(i).join("") : "";
  let low = 1;
  let high = chunks.length;
  while (low < high) {
    const mid = (low + high) >> 1;
    if (fits(cut(mid))) {
      high = mid;
    } else {
      low = mid + 1;
    }
  }
  tail.textContent = cut(low);
}

export const SvalAddressDisplay = {
  /**
   * After the window's delayed startup: draws the label over the field and
   * keeps it on the selected tab's address.
   *
   * @param {Window} win A browser window.
   */
  startWindow(win) {
    const doc = win.document;
    const { gURLBar } = win;
    const box = gURLBar.querySelector(".urlbar-input-box");
    if (!box) {
      return;
    }
    const label = doc.createElementNS(HTML_NS, "span");
    label.id = "sval-urlbar-domain";
    label.setAttribute("aria-hidden", "true");
    const hostEl = doc.createElementNS(HTML_NS, "span");
    hostEl.className = "sval-urlbar-host";
    const hostText = doc.createElementNS(HTML_NS, "bdi");
    hostText.dir = "ltr";
    hostEl.append(hostText);
    const tailEl = doc.createElementNS(HTML_NS, "span");
    tailEl.className = "sval-urlbar-tail";
    // The Launcher's key, which `SvalLauncher` writes.
    const keyEl = lazy.keyCapElement(doc, lazy.launcherKeyText(doc));
    keyEl.id = URLBAR_KEY_ID;
    label.append(hostEl, tailEl, keyEl);
    box.append(label);

    // A label that is not shown measures nothing, so the resize observer
    // fits it again once it shows. Its width, host, tail and key cap decide
    // a fit, which lays the window out for each candidate it measures, so a
    // fit none of them changed for is skipped. The width is the one the
    // resize observer reported, which reads no layout.
    let chunks = [];
    let room = 0;
    let fitted = null;
    const fit = () => {
      const inputs = JSON.stringify([
        room,
        hostEl.textContent,
        keyEl.textContent,
        chunks,
      ]);
      if (inputs === fitted) {
        return;
      }
      fitted = inputs;
      fitAddress({ label, tail: tailEl, key: keyEl }, chunks);
    };
    new win.MutationObserver(fit).observe(keyEl, {
      childList: true,
      characterData: true,
      subtree: true,
    });
    const showLabel = () => {
      const mode = Services.prefs.getStringPref(DISPLAY_PREF, "domain");
      let uri = lazy.SvalTabBrowser.of(win).currentURI;
      try {
        uri = Services.io.createExposableURI(uri);
      } catch {}
      const domain = displayDomain(uri);
      const host = domain || displayExtension(uri);
      hostText.textContent = host;
      hostEl.toggleAttribute("data-extension", !domain && !!host);
      chunks =
        domain && mode !== "domain"
          ? tailChunks(addressTail(uri, gURLBar.untrimmedValue ?? "", mode))
          : [];
      fit();
      gURLBar.toggleAttribute("sval-domain-only", !!host);
    };
    const update = showLabel;
    const resized = new win.ResizeObserver(entries => {
      for (const entry of entries) {
        if (entry.target === label) {
          room = entry.contentRect.width;
        }
      }
      fit();
    });
    resized.observe(label);
    // `UrlbarInput.setURI` fires this once the field holds the address the
    // tail is read from.
    gURLBar.inputField.addEventListener("SetURI", showLabel);
    // A tab switch calls this too (`tabbrowser.updateCurrentBrowser`).
    const listener = {
      onLocationChange: update,
      QueryInterface: ChromeUtils.generateQI([
        "nsIWebProgressListener",
        "nsISupportsWeakReference",
      ]),
    };
    lazy.SvalTabBrowser.of(win).addProgressListener(listener);
    const lifetime = SvalScope.forWindow(win);
    lifetime.add(() => resized.disconnect());
    lifetime.add(() =>
      lazy.SvalTabBrowser.of(win).removeProgressListener(listener)
    );
    lifetime.pref(DISPLAY_PREF, showLabel);
    update();
  },
};
