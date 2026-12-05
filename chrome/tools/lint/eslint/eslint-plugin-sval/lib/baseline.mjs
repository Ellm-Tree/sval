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
  "browser/components/sval/test/browser/browser_sval_agent_alerts.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_agent_apps.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_clipboard.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_focus.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_hand_over.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_handoff.js": {
    "bare-click": 6,
  },
  "browser/components/sval/test/browser/browser_sval_agent_on_pages.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_agent_on_peeks_and_quick_peeks.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_agent_overlay.js": {
    "bare-click": 11,
  },
  "browser/components/sval/test/browser/browser_sval_agent_overlay_fullscreen.js":
    {
      "bare-click": 2,
    },
  "browser/components/sval/test/browser/browser_sval_agent_quick_peek.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_stop.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_agent_tab_owner.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_take_control_hands_over.js":
    {
      "bare-click": 4,
    },
  "browser/components/sval/test/browser/browser_sval_agent_uploads.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_watched_tabs.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_agent_window_nodes.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_archive.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_back_to_opener.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_backup_key.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_battery_saver.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_button.js": {
    "bare-click": 11,
  },
  "browser/components/sval/test/browser/browser_sval_choice.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_deleted_page_leaves_tabs.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_dialog_hold.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_dropdowns.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_element_picker_scope.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_element_snip.js": {
    "bare-click": 15,
  },
  "browser/components/sval/test/browser/browser_sval_extension_workspaces.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_extensions_menu_pinned.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_extensions_menu_site_switch.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_favorites.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_favorites_menu.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_field.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_fields_in_dialogs.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_form_setting_control.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_header_overflow.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_header_popovers.js": {
    "hand-rolled-tolerance": 11,
  },
  "browser/components/sval/test/browser/browser_sval_history_unstored_visits.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_history_workspaces.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_home_favorites.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_home_page.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_icon_audit.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_isolated_workspaces_windows.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_keep_links.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_keyboard_shortcuts.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_commands.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_copy_address.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_launcher_float.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_home.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_home_keys.js": {
    "bare-click": 7,
  },
  "browser/components/sval/test/browser/browser_sval_launcher_top_sites.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_list.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_local_addresses.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_long_host.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_media_button.js": {
    "bare-click": 9,
  },
  "browser/components/sval/test/browser/browser_sval_media_gate_tab.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_page_popup.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_panel.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_panel_context_menu.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_panel_toolbar.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_peek.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_peek_shown.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_pins.js": {
    "bare-click": 8,
  },
  "browser/components/sval/test/browser/browser_sval_pins_draw.js": {
    "bare-click": 11,
  },
  "browser/components/sval/test/browser/browser_sval_pins_folders.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_pins_launch.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_pins_links.js": {
    "bare-click": 5,
  },
  "browser/components/sval/test/browser/browser_sval_pins_menus.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_pip_on_tab_switch.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_preferences_session_restore.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_private_sessions.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_prompt_page.js": {
    "bare-click": 4,
  },
  "browser/components/sval/test/browser/browser_sval_protection_button.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_protection_search_terms.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_quick_peek.js": {
    "bare-click": 18,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_click.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_prompts.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_quick_peek_protection.js":
    {
      "bare-click": 2,
    },
  "browser/components/sval/test/browser/browser_sval_search_engine_remove.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_select_icons.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_settings_lists.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_settings_reorder.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_settings_search_field.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_settings_switches.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_site_controls_elements.js":
    {
      "bare-click": 1,
    },
  "browser/components/sval/test/browser/browser_sval_site_styles_editor.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_sites_category.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_split_row.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_split_view.js": {
    "hand-rolled-tolerance": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switch.js": {
    "bare-click": 8,
  },
  "browser/components/sval/test/browser/browser_sval_switch_lands.js": {
    "bare-click": 2,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_menu.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_switcher_strip.js": {
    "bare-click": 3,
  },
  "browser/components/sval/test/browser/browser_sval_tailnet_settings.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_translate_cell.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/browser_sval_zero_g.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_agent_sites_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_favorites_menu_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_pins_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_private_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_switcher_helpers.js": {
    "bare-click": 1,
  },
  "browser/components/sval/test/browser/sval_take_control_helpers.js": {
    "bare-click": 2,
  },
};
