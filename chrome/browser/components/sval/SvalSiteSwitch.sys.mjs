/* SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
 * Copyright 2026 Ellm Tree, Inc. */

/**
 * The rules of a switch a person turns on for a site: off everywhere until a
 * rule says otherwise.
 *
 * A rule is for a site, as `siteOf` cuts one, or for a host under it. Each is
 * a pref of its own, the switch's branch and the site or host, holding `"on"`
 * or `"off"`, and settings sync carries each as a setting of its own. A name
 * without a rule takes the rule of the nearest name above it.
 */

import {
  inheritedRule,
  mostSpecificRule,
} from "moz-src:///browser/components/sval/SvalSite.sys.mjs";

/**
 * @param {*} rule
 * @returns {boolean} Whether `rule` is one.
 */
function isRule(rule) {
  return rule === "on" || rule === "off";
}

/**
 * @param {string} branch The pref branch the switch keeps its rules under.
 * @returns {object} The switch's rules, for its store to take as its own.
 */
export function siteSwitch(branch) {
  return {
    /**
     * @returns {Map<string, "on"|"off">} Every rule, by the site or host it
     *   is saved under.
     */
    rules() {
      const rules = [];
      for (const pref of Services.prefs.getChildList(branch)) {
        const name = pref.slice(branch.length);
        const rule = name && this.ruleFor(name);
        if (rule) {
          rules.push([name, rule]);
        }
      }
      return new Map(rules.sort(([a], [b]) => a.localeCompare(b)));
    },

    /**
     * @param {string} name A site or a host.
     * @returns {"on"|"off"|undefined} The rule saved under `name` itself.
     */
    ruleFor(name) {
      const pref = branch + name;
      const rule =
        Services.prefs.getPrefType(pref) === Ci.nsIPrefBranch.PREF_STRING &&
        Services.prefs.getStringPref(pref);
      return isRule(rule) ? rule : undefined;
    },

    /**
     * @param {string} name A site or a host.
     * @returns {boolean} Whether `name` has a rule of its own.
     */
    hasRule(name) {
      return this.ruleFor(name) !== undefined;
    },

    /**
     * @param {string} host A host or a site, as `scopeOfName` names it.
     * @returns {boolean} Whether the switch is on for a page of `host`: the
     *   rule of the most specific name above it, off where none has one.
     */
    onFor(host) {
      return mostSpecificRule(host, name => this.ruleFor(name))?.rule === "on";
    },

    /**
     * What `name` gets without a rule of its own: the rule of the nearest
     * name above it, or off.
     *
     * @param {string} name
     * @returns {boolean}
     */
    inheritedFor(name) {
      return inheritedRule(name, above => this.ruleFor(above))?.rule === "on";
    },

    /**
     * Turns the switch on or off for a site or a host. A choice that matches
     * what the name gets without a rule takes its rule away rather than
     * storing one (host-scoped rules spec §2).
     *
     * @param {string} name
     * @param {boolean} on
     */
    setOn(name, on) {
      if (on === this.inheritedFor(name)) {
        this.removeRule(name);
      } else {
        Services.prefs.setStringPref(branch + name, on ? "on" : "off");
      }
    },

    /** @param {string} name A site or a host. */
    removeRule(name) {
      Services.prefs.clearUserPref(branch + name);
    },
  };
}
