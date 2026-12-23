// SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
// Copyright 2026 Ellm Tree, Inc.

import WebKit

/// Markup's side in the page (markup spec §8.1), run in the app's own
/// script world (`.defaultClient`), where the page sees neither its
/// functions nor its state. It finds each note's text or element and
/// reports where they are; the app draws them (`MarkupLayer`), since
/// anything put in the page's DOM is the page's to read, whatever world put
/// it there.
enum MarkupScript {
    /// What the page says once its layout may have moved a note.
    static let movedMessage = "svalMarkupMoved"

    /// Where one note is on the page, in CSS pixels from the document's
    /// top left.
    struct Placed: Decodable {
        let id: String
        /// The text's line boxes, or the element's box; none when the
        /// page doesn't show it.
        let rects: [[Double]]
        /// `lost` when the page no longer has it, `hidden` when it hides
        /// it now (`AWAY_LABELS`), nil when it shows.
        let away: String?
    }

    struct Located: Decodable {
        let notes: [Placed]
        /// The document's width in CSS pixels, which sets how many of the
        /// web view's points a CSS pixel takes.
        let width: Double
    }

    /// Finds `notes` on the page in `view`, each as `{ id, selectors }`.
    @MainActor
    static func locate(_ notes: [[String: Any]], in view: WKWebView) async -> Located? {
        await call("locate(notes)", ["notes": notes], in: view)
    }

    /// Whether the fragment of the page's address names one of its
    /// elements (`SvalMarkupAnchors.fragmentNamesElement`).
    @MainActor
    static func fragmentNamesElement(in view: WKWebView) async -> Bool {
        await call("fragmentNamesElement()", [:], in: view) ?? false
    }

    /// Where the page in `view` is read: the first line of text on screen, as
    /// a note's quote, and the share of the page above the screen.
    struct Place: Decodable, Equatable {
        var at: Double
        var quote: String?
        var prefix: String?
        var suffix: String?
    }

    @MainActor
    static func place(in view: WKWebView) async -> Place? {
        await call("reading()", [:], in: view)
    }

    /// Scrolls the page in `view` to `place`, read on another device, and
    /// gives where it was.
    @MainActor
    static func go(to place: DirectPlace, in view: WKWebView) async -> Double? {
        var shape: [String: Any] = ["at": place.at]
        if let quote = place.quote {
            shape["quote"] = ["exact": quote.exact, "prefix": quote.prefix, "suffix": quote.suffix]
        }
        return await call("go(place)", ["place": shape], in: view)
    }

    /// Scrolls the page in `view` back to `y`, where `go` found it.
    @MainActor
    static func back(to y: Double, in view: WKWebView) async {
        let _: Bool? = await call("back(y)", ["y": y], in: view)
    }

    @MainActor
    private static func call<T: Decodable>(_ expression: String, _ arguments: [String: Any],
                                           in view: WKWebView) async -> T? {
        let body = source + "\nreturn JSON.stringify(globalThis.__svalMarkup.\(expression));"
        guard let json = try? await view.callAsyncJavaScript(body, arguments: arguments, contentWorld: .defaultClient)
                as? String else { return nil }
        return try? JSONDecoder().decode(T.self, from: Data(json.utf8))
    }

    /// A port of the desktop's `SvalMarkupAnchors.sys.mjs`: the page's
    /// readable text, a quote found again by its context and position with
    /// a shown occurrence winning, and an element by a selector that names
    /// it alone. Once asked, it watches the page's layout and size, and
    /// says when they change, at most every quarter second.
    static let source = #"""
    (() => {
      if (globalThis.__svalMarkup) return;
      const CONTEXT = 32;
      const UNREAD = new Set(["SCRIPT", "STYLE", "NOSCRIPT", "TEMPLATE", "TEXTAREA", "SELECT", "OPTION"]);

      function pageText(root) {
        const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, {
          acceptNode(node) {
            for (let el = node.parentElement; el && el !== root; el = el.parentElement) {
              if (UNREAD.has(el.tagName)) return NodeFilter.FILTER_REJECT;
            }
            return NodeFilter.FILTER_ACCEPT;
          },
        });
        const nodes = [], starts = [];
        let text = "";
        for (let node = walker.nextNode(); node; node = walker.nextNode()) {
          nodes.push(node);
          starts.push(text.length);
          text += node.data;
        }
        return { text, nodes, starts };
      }

      function sharedEnd(a, b) {
        let n = 0;
        while (n < a.length && n < b.length && a[a.length - 1 - n] === b[b.length - 1 - n]) n++;
        return n;
      }

      function sharedStart(a, b) {
        let n = 0;
        while (n < a.length && n < b.length && a[n] === b[n]) n++;
        return n;
      }

      function isShown(index, at) {
        let i = 0;
        while (i + 1 < index.nodes.length && index.starts[i + 1] <= at) i++;
        return !!index.nodes[i]?.parentElement?.checkVisibility({ visibilityProperty: true });
      }

      function rangeOf(index, start, end) {
        const locateAt = (offset, isEnd) => {
          let i = 0;
          while (i + 1 < index.nodes.length &&
                 (isEnd ? index.starts[i + 1] < offset : index.starts[i + 1] <= offset)) i++;
          return [index.nodes[i], offset - index.starts[i]];
        };
        const range = document.createRange();
        range.setStart(...locateAt(start, false));
        range.setEnd(...locateAt(end, true));
        return range;
      }

      function findQuote(index, selectors) {
        const quote = selectors?.find(s => s.type === "TextQuoteSelector");
        if (!quote?.exact) return null;
        const position = selectors.find(s => s.type === "TextPositionSelector");
        let best = null;
        for (let at = index.text.indexOf(quote.exact); at >= 0; at = index.text.indexOf(quote.exact, at + 1)) {
          const end = at + quote.exact.length;
          const context = sharedEnd(index.text.slice(Math.max(0, at - CONTEXT), at), quote.prefix ?? "") +
            sharedStart(index.text.slice(end, end + CONTEXT), quote.suffix ?? "");
          const distance = position ? Math.abs(position.start - at) : 0;
          const shown = isShown(index, at);
          if (!best || (shown && !best.shown) ||
              (shown === best.shown && (context > best.context ||
                (context === best.context && distance < best.distance)))) {
            best = { at, end, context, distance, shown };
          }
        }
        return best ? { range: rangeOf(index, best.at, best.end), shown: best.shown } : null;
      }

      function findElement(selectors) {
        const css = selectors?.find(s => s.type === "CssSelector")?.value;
        if (!css) return null;
        let found;
        try { found = document.querySelectorAll(css); } catch { return null; }
        return found.length === 1 ? found[0] : null;
      }

      const box = r => [r.left + scrollX, r.top + scrollY, r.width, r.height];

      // A range's boxes, one per line: the boxes of a line's text nodes,
      // which a link or a styled word splits, joined into one band.
      function lines(rects) {
        const out = [];
        for (const r of [...rects].sort((a, b) => a.top - b.top || a.left - b.left)) {
          const line = out.find(l => Math.min(l.bottom, r.bottom) - Math.max(l.top, r.top) >
            Math.min(l.bottom - l.top, r.height) / 2);
          if (line) {
            line.left = Math.min(line.left, r.left);
            line.right = Math.max(line.right, r.right);
            line.top = Math.min(line.top, r.top);
            line.bottom = Math.max(line.bottom, r.bottom);
          } else {
            out.push({ left: r.left, right: r.right, top: r.top, bottom: r.bottom });
          }
        }
        return out.map(l => [l.left + scrollX, l.top + scrollY, l.right - l.left, l.bottom - l.top]);
      }

      function place(index, selectors) {
        if (selectors?.some(s => s.type === "CssSelector")) {
          const el = findElement(selectors);
          if (!el) return { rects: [], away: "lost" };
          const r = el.getBoundingClientRect();
          if (!el.checkVisibility({ visibilityProperty: true }) || !r.width || !r.height) {
            return { rects: [], away: "hidden" };
          }
          return { rects: [box(r)], away: null };
        }
        const found = findQuote(index, selectors);
        if (!found) return { rects: [], away: "lost" };
        const rects = lines([...found.range.getClientRects()].filter(r => r.width && r.height));
        return found.shown && rects.length ? { rects, away: null } : { rects: [], away: "hidden" };
      }

      let watching = false, timer = null;
      function watch() {
        if (watching) return;
        watching = true;
        const moved = () => {
          if (timer) return;
          timer = setTimeout(() => {
            timer = null;
            webkit.messageHandlers.svalMarkupMoved.postMessage(null);
          }, 250);
        };
        new ResizeObserver(moved).observe(document.documentElement);
        new MutationObserver(moved).observe(document.documentElement,
          { childList: true, subtree: true, characterData: true, attributes: true,
            attributeFilter: ["class", "style", "hidden", "open"] });
      }

      globalThis.__svalMarkup = {
        locate(notes) {
          const index = document.body ? pageText(document.body) : { text: "", nodes: [], starts: [] };
          const out = notes.map(note => ({ id: note.id, ...place(index, note.selectors) }));
          watch();
          return { notes: out, width: document.documentElement.scrollWidth };
        },
        reading() {
          const room = document.documentElement.scrollHeight - innerHeight;
          const out = { at: room > 0 ? Math.min(1, Math.max(0, scrollY / room)) : 0 };
          if (!document.body || out.at === 0) return out;
          // A header that stays on screen as the page scrolls says nothing
          // of where the page is.
          const stays = el => {
            for (; el; el = el.parentElement) {
              if (["fixed", "sticky"].includes(getComputedStyle(el).position)) return true;
            }
            return false;
          };
          for (let y = 8; y < innerHeight; y += 12) {
            for (const x of [innerWidth / 2, innerWidth / 4, 24]) {
              const caret = document.caretRangeFromPoint(x, y);
              const node = caret?.startContainer;
              if (node?.nodeType !== Node.TEXT_NODE || !node.data.trim() || stays(node.parentElement)) continue;
              const index = pageText(document.body);
              const i = index.nodes.indexOf(node);
              if (i < 0) continue;
              // From the start of the word under the point, to the end of
              // its text node at most, since a desktop layout of the page
              // may put other text after it.
              let from = Math.min(caret.startOffset, node.data.length - 1);
              while (from > 0 && /\S/.test(node.data[from - 1])) from--;
              let exact = node.data.slice(from, from + 80).trimEnd();
              if (exact.trim().length < 12) {
                from = 0;
                exact = node.data.slice(0, 80).trimEnd();
              }
              // A word or two alone, as a link's text, is found again in
              // the wrong place.
              if (exact.trim().length < 12) continue;
              const line = document.createRange();
              line.setStart(node, from);
              line.setEnd(node, from + exact.length);
              const box = line.getBoundingClientRect();
              if (box.bottom <= 0 || box.top >= innerHeight) continue;
              const start = index.starts[i] + from, end = start + exact.length;
              return { ...out, quote: exact, prefix: index.text.slice(Math.max(0, start - CONTEXT), start),
                       suffix: index.text.slice(end, end + CONTEXT) };
            }
          }
          return out;
        },
        // Scrolls to where another device read the page (direct sync spec
        // §6.2), as the desktop's `SvalHandoffChild` does: the text first,
        // and the share of the page where the page doesn't show it. Once
        // the document is parsed, and again once its images have loaded,
        // unless the user has touched it. Gives where the page was, for Go
        // Back.
        go(place) {
          const before = scrollY;
          const move = () => {
            const quote = place.quote && [{ type: "TextQuoteSelector", ...place.quote }];
            const found = place.at > 0 && document.body ? findQuote(pageText(document.body), quote) : null;
            const r = found?.range.getBoundingClientRect();
            if (found?.shown && r && r.width && r.height) {
              const el = found.range.startContainer.parentElement;
              el.scrollIntoView({ block: "start", behavior: "instant" });
              scrollBy({ top: found.range.getBoundingClientRect().top - el.getBoundingClientRect().top, behavior: "instant" });
              return;
            }
            const room = document.documentElement.scrollHeight - innerHeight;
            scrollTo({ top: room * place.at, behavior: "instant" });
          };
          move();
          if (document.readyState !== "complete") {
            let used = false;
            const use = event => { used ||= event.isTrusted; };
            const uses = ["touchstart", "pointerdown", "wheel", "keydown"];
            for (const type of uses) addEventListener(type, use, { capture: true, passive: true });
            addEventListener("load", () => {
              for (const type of uses) removeEventListener(type, use, { capture: true });
              if (!used) move();
            }, { once: true });
          }
          return before;
        },
        back(y) {
          scrollTo({ top: y, behavior: "instant" });
          return true;
        },
        fragmentNamesElement() {
          const hash = location.hash.slice(1);
          if (!hash) return false;
          let id = hash;
          try { id = decodeURIComponent(hash); } catch {}
          return !!document.getElementById(id) || !!document.getElementsByName(id).length;
        },
      };
    })();
    """#
}
