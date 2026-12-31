/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * Sval's export page (export spec §3), opened by `SvalExport.askExport`.
 *
 * The page offers the targets, the workspaces (all ticked), Favorites and,
 * for Safari alone, History: no other browser imports history from a file.
 * Export hands the choices to `window.arguments[0].save`, which asks where
 * and writes the file; the page then shows that target's notice and a
 * Done button.
 */

/* import-globals-from import-picker.js */

"use strict";

const { htmlElement } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalDom.sys.mjs"
);
const { SvalLog } = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalLog.sys.mjs"
);

/** Formats a message of `sval/export.ftl`. */
const exportText = ChromeUtils.importESModule(
  "moz-src:///browser/components/sval/SvalText.sys.mjs"
).textFrom("sval/export.ftl");

const SvalExportPage = {
  start() {
    const args = window.arguments[0];
    const doc = document;
    const $ = selector => doc.querySelector(selector);
    // A workspace's icon (`SvalWorkspaceEntries.workspaceIcon`).
    const icon = workspace => {
      if (workspace.mark) {
        const mark = htmlElement(doc, "span", { className: "sval-im-mark" });
        mark.style.setProperty("--sval-im-mark", `url("${workspace.mark}")`);
        return mark;
      }
      return workspace.emoji
        ? htmlElement(
            doc,
            "span",
            { className: "sval-im-emoji" },
            workspace.emoji
          )
        : "";
    };
    const state = { target: args.target };
    const exportButton = $(".sval-ex-export");
    const cancelButton = $(".sval-ex-cancel");

    const targetOf = key => args.targets.find(t => t.key === key);
    const sync = () => {
      const target = targetOf(state.target);
      const complete = target.format === "complete";
      $(".sval-ex-choices").hidden = complete;
      $(".sval-ex-complete").hidden = !complete;
      $(".sval-ex-history-row").hidden = target.format !== "safari";
      exportButton.disabled = !complete && !chosen().any;
    };
    const chosen = () => {
      const workspaces = [...doc.querySelectorAll(".sval-ex-workspace")]
        .filter(box => box.checked)
        .map(box => box.value);
      const favorites = $(".sval-ex-favorites").checked;
      const history =
        targetOf(state.target).format === "safari" &&
        $(".sval-ex-history").checked;
      return {
        workspaces,
        favorites,
        history,
        any: !!(workspaces.length || favorites || history),
      };
    };

    const targets = $(".sval-ex-targets");
    for (const target of args.targets) {
      const logo =
        target.key === "sval"
          ? htmlElement(doc, "img", {
              className: "sval-im-logo",
              src: "chrome://browser/content/sval/sval-glyph.svg",
              alt: "",
            })
          : SvalImportPicker.logo(doc, target.key, "sval-im-logo");
      logo.slot = "icon";
      targets.append(
        htmlElement(
          doc,
          "sval-choice-option",
          { className: "sval-ex-target", value: target.key },
          logo,
          target.name
        )
      );
    }
    targets.value = state.target;
    targets.addEventListener("change", () => {
      state.target = targets.value;
      sync();
    });

    const list = $(".sval-ex-workspaces");
    for (const workspace of args.workspaces) {
      const box = htmlElement(doc, "sval-checkbox", {
        className: "sval-ex-workspace",
        value: workspace.id,
        checked: true,
      });
      box.addEventListener("change", sync);
      list.append(
        htmlElement(
          doc,
          "li",
          { className: "sval-im-window" },
          htmlElement(
            doc,
            "label",
            { className: "sval-im-check" },
            box,
            icon(workspace),
            workspace.name
          )
        )
      );
    }
    for (const box of doc.querySelectorAll(
      ".sval-ex-favorites, .sval-ex-history"
    )) {
      box.addEventListener("change", sync);
    }

    $(".sval-ex").addEventListener("submit", async event => {
      event.preventDefault();
      if (exportButton.dataset.done) {
        window.close();
        return;
      }
      const { workspaces, favorites, history } = chosen();
      exportButton.disabled = true;
      let notice = null;
      let failed = false;
      try {
        notice = await args.save({
          target: state.target,
          workspaces,
          favorites,
          history,
        });
      } catch (err) {
        SvalLog.error(
          `export: the file was not saved: ${SvalLog.errorName(err)}`
        );
        failed = true;
      }
      exportButton.disabled = false;
      if (!notice && !failed) {
        return;
      }
      const box = $(".sval-ex-notice");
      box.replaceChildren(
        ...(failed
          ? [htmlElement(doc, "p", {}, exportText("export-failed"))]
          : [
              htmlElement(
                doc,
                "p",
                { className: "sval-ex-saved" },
                exportText("export-saved")
              ),
              ...notice.map(line => htmlElement(doc, "p", {}, line)),
            ])
      );
      box.hidden = false;
      if (!failed) {
        $(".sval-ex-body").hidden = true;
        cancelButton.hidden = true;
        exportButton.textContent = exportText("export-done");
        exportButton.dataset.done = "true";
      }
    });
    cancelButton.addEventListener("click", () => window.close());
    sync();
  },
};

if (document.readyState === "loading") {
  document.addEventListener("DOMContentLoaded", () => SvalExportPage.start(), {
    once: true,
  });
} else {
  SvalExportPage.start();
}
