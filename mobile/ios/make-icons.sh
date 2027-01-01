#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.

# Writes Generated/Icons.xcassets from the desktop's own glyphs, so the app
# draws the same shields the desktop does. XcodeGen runs it before it
# writes the project (project.yml, preGenCommand).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
icons="$here/../../chrome/browser/components/sval/protection-icons"
out="$here/Generated/Icons.xcassets"
rm -rf "$out"
mkdir -p "$out"
printf '{"info":{"author":"xcode","version":1}}\n' > "$out/Contents.json"
header="$here/../../chrome/browser/components/sval/header-icons"
sync="$here/../../chrome/browser/components/sval/sync-icons"
# Firefox paints its chrome icons through context-fill, which an asset
# catalog doesn't know: the glyphs are drawn in black and tinted as
# templates instead.
for path in "$icons/pr-shield.svg" "$icons/pr-shield-off.svg" \
    "$icons/sc-shield-plain.svg" "$icons/sc-external.svg" \
    "$header/back.svg" "$header/forward.svg" "$header/reload.svg" "$header/stop.svg" \
    "$sync/satellite.svg" "$sync/badge-bang.svg" "$sync/badge-pause.svg" \
    "$header/javascript.svg" "$header/javascript-off.svg" "$header/media.svg" "$header/split.svg" "$header/private.svg" \
    "$here/../../chrome/browser/components/sval/workspace-isolated.svg" \
    "$here/../../chrome/browser/components/sval/agent-robot.svg" \
    "$here/../../chrome/browser/components/sval/device-phone.svg" \
    "$here/../../chrome/browser/components/sval/device-tablet.svg"; do
  name=$(basename "$path" .svg)
  set="$out/$name.imageset"
  mkdir -p "$set"
  sed -e 's/stroke="context-fill\( black\)\{0,1\}"/stroke="#000"/' -e 's/ stroke-opacity="context-fill-opacity"//' \
    -e 's/fill="context-fill\( black\)\{0,1\}"/fill="#000"/' -e 's/ fill-opacity="context-fill-opacity"//' \
    "$path" > "$set/$name.svg"
  cat > "$set/Contents.json" <<JSON
{"images":[{"filename":"$name.svg","idiom":"universal"}],"info":{"author":"xcode","version":1},
 "properties":{"preserves-vector-representation":true,"template-rendering-intent":"template"}}
JSON
done

# Each agent app's mark (SvalAgentBrands.sys.mjs), tinted as the robot is.
for path in "$here/../../chrome/browser/components/sval/agent-brands/"*.svg; do
  name=agent-brand-$(basename "$path" .svg)
  set="$out/$name.imageset"
  mkdir -p "$set"
  sed -e 's/fill="context-fill\( black\)\{0,1\}"/fill="#000"/' -e 's/ fill-opacity="context-fill-opacity"//' \
    "$path" > "$set/$name.svg"
  cat > "$set/Contents.json" <<JSON
{"images":[{"filename":"$name.svg","idiom":"universal"}],"info":{"author":"xcode","version":1},
 "properties":{"preserves-vector-representation":true,"template-rendering-intent":"template"}}
JSON
done

# Markup's glyphs, under the names the desktop gives them (SvalIcons.sys.mjs).
chrome="$here/../../chrome/browser/components/sval"
for pair in markup:icons/highlighter markup-comment:icons/message-square-text markup-todo:icons/list-todo \
    markup-open:icons/square markup-done:icons/square-check markup-page:icons/file-text \
    markup-element:icons/mouse-pointer-2 markup-person:icons/user-round markup-lost:icons/link-2-off \
    markup-hidden:icons/eye-off markup-closed:icons/message-square close:icons/x delete:dialog-icons/trash-2 \
    feed-rss:icons/rss feed-github:icons/github feed-forgejo:icons/forgejo feed-gitlab:icons/gitlab \
    crosslink:icons/waypoints link-docking:icons/route; do
  name=${pair%%:*}
  path="$chrome/${pair#*:}.svg"
  set="$out/$name.imageset"
  mkdir -p "$set"
  sed -e 's/stroke="context-fill[^"]*"/stroke="#000"/' -e 's/ stroke-opacity="context-fill-opacity"//' \
    -e 's/fill="context-fill[^"]*"/fill="#000"/' -e 's/ fill-opacity="context-fill-opacity"//' \
    "$path" > "$set/$name.svg"
  cat > "$set/Contents.json" <<JSON
{"images":[{"filename":"$name.svg","idiom":"universal"}],"info":{"author":"xcode","version":1},
 "properties":{"preserves-vector-representation":true,"template-rendering-intent":"template"}}
JSON
done

# Art drawn as it is, not tinted: the home page's starfield and the marks. A size, in points, replaces an
# SVG's own width and height: actool rasterises an SVG at its stated size at
# each scale, so the stated size is the largest the app draws it.
art() {
  name=$1 path=$2 size=${3:-}
  set="$out/$name.imageset"
  mkdir -p "$set"
  file=$(basename "$path")
  if [ -n "$size" ]; then
    sed -e "1s/^\(<svg[^>]*\) width=\"[^\"]*\"/\1 width=\"$size\"/" \
      -e "1s/^\(<svg[^>]*\) height=\"[^\"]*\"/\1 height=\"$size\"/" "$path" > "$set/$file"
  else
    cp "$path" "$set/$file"
  fi
  cat > "$set/Contents.json" <<JSON
{"images":[{"filename":"$file","idiom":"universal"}],"info":{"author":"xcode","version":1},
 "properties":{"preserves-vector-representation":true,"template-rendering-intent":"original"}}
JSON
}
art starfield "$here/../../chrome/browser/components/sval/home/starfield-stars-only-1920x1080.svg"
# Dropbox's tab as the desktop draws it, in Dropbox's own colours: its
# brand rules forbid recolouring it. The size is the folder choice's tile.
art service-dropbox "$here/../../chrome/browser/components/sval/sync-services/dropbox.svg" 48
# Nextcloud's logo on its own blue, a tile as Dropbox's is.
art service-nextcloud "$here/../../chrome/browser/components/sval/sync-services/nextcloud.svg" 48
# OneDrive's cloud, in Microsoft's own blue, at the size it has on its tile.
art service-onedrive "$here/../../chrome/browser/components/sval/sync-services/onedrive.svg" 32
# Google Drive's logo, which Google's branding page lets an app resize only.
art service-googledrive "$here/../../chrome/browser/components/sval/sync-services/googledrive.svg" 32
# The marks at the home page's size (DeviceHome.swift, WalkthroughMark),
# the largest the app draws one.
art mark-private "$here/../../branding/sval/content/app-icon-private-unplated.svg" 144
art mark "$here/../../branding/sval/content/app-icon-unplated.svg" 144
art mark-light "$here/../../branding/sval/content/app-icon-unplated-light.svg" 144

# The home screen icon, in the layered format iOS draws Liquid Glass from:
# the plate and its stars, then the globe and the "S" as glass, each a
# group of its own so the system lights and shadows them apart. Groups and
# layers are listed front to back.
icon="$here/Generated/AppIcon.icon"
rm -rf "$icon"
mkdir -p "$icon/Assets"
cp "$here/../../branding/sval/ios/back.png" "$here/../../branding/sval/ios/globe.png" \
  "$here/../../branding/sval/ios/letter.png" "$icon/Assets/"
cat > "$icon/icon.json" <<'JSON'
{
  "groups" : [
    { "layers" : [ { "glass" : true, "image-name" : "letter.png", "name" : "letter" } ],
      "shadow" : { "kind" : "neutral", "opacity" : 0.5 },
      "translucency" : { "enabled" : false, "value" : 0.5 } },
    { "layers" : [ { "glass" : true, "image-name" : "globe.png", "name" : "globe" } ],
      "shadow" : { "kind" : "neutral", "opacity" : 0.5 },
      "translucency" : { "enabled" : false, "value" : 0.5 } },
    { "layers" : [ { "glass" : false, "image-name" : "back.png", "name" : "back" } ],
      "shadow" : { "kind" : "none", "opacity" : 0.5 },
      "translucency" : { "enabled" : false, "value" : 0.5 } }
  ],
  "supported-platforms" : { "squares" : [ "iOS" ] }
}
JSON
