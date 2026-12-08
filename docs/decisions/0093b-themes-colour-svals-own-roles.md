# 0093b. Themes colour Sval's own roles

**Status:** Accepted on 2026-12-07. Specified in `docs/superpowers/specs/2026-10-16-extension-compatibility-design.md`, §3.

## Context

Firefox themes come as theme add-ons and from ordinary extensions that call
`theme.update`, such as Adaptive Tab Bar Color, which recolours the window
for each site, and Firefox Color. Both set colours under Firefox's keys, and
Firefox writes them as its own CSS variables on the window. Sval's chrome is
drawn from its own roles, solved for contrast over the Workspace's colour
([0093](0093-sval-draws-its-own-chrome.md)), so Firefox's variables recolour
whichever parts happen to read them, can leave text unreadable, and take light
or dark away from Settings › Theme. A Workspace's colour marks where the user
is, and it syncs.

Writing a theme's colours into the Workspace is rejected: they would sync to
devices without the extension, and removing the extension would leave them.

## Decision

Sval installs every theme add-on and runs `theme.update`, and takes the
colours alone. Each key maps to one of Sval's roles, laid over the window's
look as a layer on this device: the frame is the window's colour, shown
exactly, and the other keys replace the roles they name. A key a theme leaves
out keeps the Workspace's look. A text or icon colour is used only where it
reads on the surface it lands on, at Sval's contrast targets, and otherwise
the role keeps the colour Sval solves. The layer is never written into the
Workspace, so the Workspace's colours show again once the theme goes.

A colour an extension gives a group through `tabGroups.update` is the same
kind of layer, on this device, and goes when the extension is removed.

Sval leaves out a theme's pictures, its light-or-dark scheme, and the keys for
surfaces Sval does not draw: sidebars, which show the window through them,
separators, the new tab page and the inactive frame. Settings › Theme keeps
choosing light or dark for Sval and for websites, and picks a theme add-on's
dark colours where it has them. `theme_experiment` stays limited to
privileged extensions, as Firefox has it. Private windows and agents' windows
ignore every extension's colours, as they wear Sval's private colours and the
agent's hue.

## Consequences

A Workspace's colour may not show while an extension colours the window, so
the Workspace's and the group's Edit dialogs name the extension above the
colours. A theme whose look comes from pictures shows only its colours. A
theme in an imported profile shows again.
