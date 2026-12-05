/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * @file The files not yet migrated: tests to the helpers in the browser
 * tests' head.js, and modules to `SvalTabs` (`bare-gbrowser`). For each, by
 * path from the top of the tree, how many hits of each baselined rule it
 * still has.
 *
 * It only shrinks. A file migrated loses its entry in the same pull request.
 * A rule fails a file with more hits than its entry allows, naming them all;
 * `sval/stale-baseline` warns about an entry that allows more than the file
 * has, naming the count to lower it to. That is a warning rather than an
 * error because a pull request branched before the entry was written can
 * remove hits without this check in its own CI, and its merge must not turn
 * main red.
 *
 * An entry reads:
 *
 *   "browser/components/sval/test/browser/browser_sval_example.js": {
 *     "unbounded-wait": 2,
 *   },
 */

export default {
  "browser/components/sval/test/browser/browser_sval_agent_page_actions.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_color_picker.js": {
    "hand-rolled-tolerance": 10,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_extension_compat.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_extension_notices.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_extensions_menu_site_switch.js":
    {
      "hand-rolled-tolerance": 1,
    },
  "browser/components/sval/test/browser/browser_sval_favorites_menu.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_first_run_tour.js": {
    "hand-rolled-tolerance": 3,
  },
  "browser/components/sval/test/browser/browser_sval_fullscreen.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_group_color_preview.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_header_popovers.js": {
    "hand-rolled-tolerance": 11,
  },
  "browser/components/sval/test/browser/browser_sval_history_sidebar.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_float.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_list_reorder.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_media_button.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_menu.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_page_popup.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_panel_edge_reveal.js": {
    "hand-rolled-tolerance": 3,
  },
  "browser/components/sval/test/browser/browser_sval_panel_footer.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_panel_toolbar.js": {
    "hand-rolled-tolerance": 5,
  },
  "browser/components/sval/test/browser/browser_sval_panel.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_popover.js": {
    "hand-rolled-tolerance": 3,
  },
  "browser/components/sval/test/browser/browser_sval_popups_stay_in_window.js":
    {
      "hand-rolled-tolerance": 4,
    },
  "browser/components/sval/test/browser/browser_sval_scroll_anchor_resize.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_site_page_hidden.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_site_styles_editor.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_split_view.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_menu.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_strip.js": {
    "hand-rolled-tolerance": 3,
  },
  "browser/components/sval/test/browser/browser_sval_tab_drag_out.js": {
    "hand-rolled-tolerance": 2,
  },
  "browser/components/sval/test/browser/browser_sval_zero_g.js": {
    "hand-rolled-tolerance": 5,
  },
};
