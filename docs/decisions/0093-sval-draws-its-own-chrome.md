# 0093. Sval draws its own chrome

**Status:** Accepted on 2026-10-09.

## Context

Sval's header and workspace panel are one surface. A workspace's colour tints
the window, and the header's shape (pills, a docked address bar, glass and
shadows) is drawn in CSS. A built-in Sval theme manifest would add a patch to
`BuiltInThemeConfig.sys.mjs` and duplicate colours the stylesheet already
needs for the tinted and private states.

## Decision

Firefox's default theme stays the one Firefox styles the window with, and
Sval's stylesheet draws every chrome colour: light, dark, a tinted workspace
and a private window. An extension's theme reaches the chrome only as colours
for Sval's own roles ([0093b](0093b-themes-colour-svals-own-roles.md)).

The header's widgets and their order are fixed, and toolbar customisation is
closed, because the stylesheet fuses neighbouring widgets into pills by id.
Pinning an extension's button works.

## Consequences

The chrome's shape is Sval's in every window, whatever theme is on. A theme
can change colours and nothing else.
