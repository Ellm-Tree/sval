# Firefox's images in Sval

Every image in Firefox's chrome that Sval could show and that is illustration or
a logo rather than a UI glyph, and what Sval does with it. An image that draws
Firefox's fox, Firefox's logo or a Mozilla product's logo is replaced wherever
a user can reach it. Mozilla's generic illustrations stay: they are MPL 2.0
files like the rest of Firefox, and carry no mark of Mozilla's.

Replacements are chrome overrides in `chrome/browser/components/sval/jar.mn`,
so no patch touches the pages that show them. Firefox's UI glyphs that Sval's
surfaces draw take Sval's art the same way, each from the entry in
`SvalIcons.sys.mjs` for what it stands for, and an image these tables replace
does too when the inventory has a name for it. `browser_sval_icon_audit.js`
fails on any Firefox image a surface still draws. A Lucide glyph stands in where
the image says what the surface is about, and Sval's mark where it said
"Firefox". The Lucide files are in `chrome/browser/components/sval/illustrations/`
and `icons/`, under ISC (`REUSE.toml`). `test_sval_firefox_assets.js` checks
that each overridden URL resolves to Sval's file.

`scripts/branding-inventory.sh` reads the first column of the tables below. It
finds every candidate image in the upstream tree: each raster over 4 KB, each
SVG over 3 KB that is not drawn in the theme's colour (`context-fill`), and
each file named for Firefox, Mozilla or one of their products. Rasters include
Windows and macOS icons, installer bitmaps, and the prebuilt installer stubs,
whose resources hold an icon. It fails on a
candidate no row covers, and on a row that matches nothing. A rebase that adds
or renames one of Mozilla's illustrations therefore fails the gate until the
image is decided here.

The script is a legal gate, run before any release and on every pull
request's first Linux half: Mozilla's trademark policy forbids modified builds
from using its marks. It also fails on any file under `branding/sval/` that
is byte-identical to a file in upstream's `browser/branding/*`, apart from an
allowlist kept in the script with a reason for each entry. `--markdown`
prints the full inventory as a report, generated on demand and never
committed.

## Replaced

| Asset | Where it shows | Disposition |
|---|---|---|
| `browser/themes/shared/addons/extensions-panel-empty-illustration.svg` | Extensions toolbar menu with no extensions listed | Lucide `puzzle` |
| `toolkit/themes/shared/illustrations/no-connection.svg` | Network error pages (offline, DNS, connection refused) | Lucide `unplug` |
| `toolkit/themes/shared/illustrations/security-error.svg` | Certificate and security error pages | Lucide `shield-alert` |
| `browser/themes/shared/identity-block/trustpanel-graphic-enabled.svg` | Site information panel (padlock), tracking protection on | Lucide `shield-check`, in the panel's colour |
| `browser/themes/shared/identity-block/trustpanel-graphic-disabled.svg` | Site information panel, protection off for the site | Lucide `shield-x`, in the panel's colour |
| `browser/themes/shared/identity-block/trustpanel-graphic-warning.svg` | Site information panel, insecure connection | Lucide `shield-alert`, in the panel's colour |
| `toolkit/themes/shared/extensions/line.svg` | about:addons badge on an extension Mozilla built (Firefox's logo) | Lucide `badge-check`; the badge's "built by Mozilla" text is true and stays |
| `browser/components/firefoxview/content/history-empty.svg` | The sidebar's empty history list, which shows only while `sidebar.revamp` is on, and Sval locks it off | Lucide `history` |
| `toolkit/themes/shared/illustrations/kit-*.svg` | Settings default-browser card, and the promo on about:pdf, which Sval keeps closed (Kit, Firefox's mascot) | Sval's app icon (`chrome://branding/content/about-logo.svg`) |
| `browser/themes/shared/sidebar/firefox.svg` | Settings About and Languages icons | Sval's glyph (`sval-glyph.svg`) |
| `browser/themes/shared/icons/window-firefox.svg` | Window icon in menus, and Settings' new windows heading | Lucide `app-window` |
| `toolkit/themes/shared/illustrations/about-license.svg` | about:license | Lucide `scale` |
| `browser/components/preferences/spell-check-promo.svg` | Settings, spelling | Lucide `spell-check` |
| `toolkit/themes/shared/icons/arrow-counterclockwise-16.svg` | Settings, restoring dismissed suggestions | Lucide `rotate-ccw` |
| `devtools/client/themes/images/aboutdebugging-firefox-logo.svg` | about:debugging sidebar, "This Sval" | Sval's glyph |
| `devtools/client/themes/images/aboutdebugging-firefox-*.svg` | about:debugging runtime page. The local runtime and a remote desktop Firefox both take it: the icon is chosen by channel alone (`getRuntimeIcon`) | Sval's app icon |
| `devtools/client/themes/images/fox-smiling.svg` | Web console's multi-line editor onboarding | Sval's app icon |
| `other-licenses/7zstub/firefox/7zSD.Win32.sfx`, `other-licenses/7zstub/firefox/7zSD.ARM64.sfx`, `other-licenses/7zstub/firefox/setup.ico` | The full Windows installer's .exe: its icon, and the names in its Properties (Firefox's logo in a box, "Mozilla", "Firefox") | Sval's copies of the stubs in `branding/sval/`, with Sval's app icon and names, which `scripts/generate-branding.sh` writes and `installer-sval-stub.patch` builds the installer from |

## Kept

| Asset | Where it shows | Disposition |
|---|---|---|
| `toolkit/themes/shared/illustrations/error-malformed-url.svg` | Certificate viewer error | Kept: a generic creature, no mark |
| `toolkit/components/aboutconfig/content/background.svg` | about:config warning | Kept: a generic warning sign |
| `browser/base/content/aboutRobots-icon.png` | The slow-page notification (`ProcessHangMonitor`), and about:robots, which Sval keeps closed | Kept: a generic robot |
| `browser/themes/shared/customizableui/empty-overflow-panel*.png`, `browser/themes/shared/customizableui/whimsy.png` | Toolbar customization | Kept: generic creatures, no mark |
| `browser/themes/shared/panic-panel/header@2x.png` | Forget button panel | Kept: a generic reset arrow |
| `browser/themes/shared/tabbrowser/connecting*.png`, `toolkit/themes/shared/media/*.png`, `toolkit/themes/shared/icons/pendingpaint.png` | Tab and media loading | Kept: spinners |
| `toolkit/components/pdfjs/content/web/images/cursor-editorTextHighlight.svg` | PDF viewer highlight cursor | Kept: a glyph |
| `toolkit/themes/shared/icons/EU-trust-mark*.svg` | Site information panel, for a site with an EU qualified certificate | Kept: the EU's mark, nominative |
| `toolkit/components/pdfjs/content/web/images/altText_disclaimer.svg` | PDF viewer alt text | Kept: generic sparkles |
| `browser/components/preferences/etp-advanced-banner.svg`, `browser/components/preferences/etp-toggle-promo.svg` | Settings, privacy | Kept: generic UI sketches |
| `browser/themes/addons/alpenglow/preview.svg` | about:addons themes | Kept: a colour preview |
| `browser/themes/*/monitor-base.png`, `browser/themes/*/monitor-border.png`, `browser/themes/*/pageInfo.png` | Set as desktop background, Page Info | Kept: generic |
| `browser/components/migration/content/brands/*.png` | Import from another browser | Kept: the other browsers' logos, nominative. Sval's import shows Chrome's, Edge's and Safari's from here, and adds Arc's and Firefox's own in `chrome/browser/components/sval/import-brands/`, also nominative: Firefox's is `browser/branding/official/default128.png`, copied unchanged, and names Firefox as the browser being imported from |
| `browser/extensions/formautofill/content/third-party/*.svg` | Saved payment cards | Removed (`remove-formautofill.delete`) |
| `browser/extensions/webcompat/shims/*.svg` | Placeholders for blocked third-party embeds | Kept: the embedded sites' logos, nominative |
| `devtools/client/themes/images/browsers/firefox.svg` | DevTools compatibility panel and responsive design mode | Kept: names Firefox as a browser a page targets, nominative |
| `devtools/client/themes/images/aboutdebugging-fenix*.svg` | about:debugging, a connected Firefox for Android | Kept: names that browser, nominative |
| `devtools/client/debugger/images/sources/*.svg` | Debugger source tree | Kept: web frameworks' logos, nominative |
| `toolkit/mozapps/installer/windows/nsis/setup.ico` | The Windows installer's and uninstaller's window and taskbar icon (`MUI_ICON`, `MUI_UNICON`) | Kept: a generic box and disc |
| `toolkit/mozapps/update/updater/updater.ico`, `toolkit/mozapps/update/updater/macbuild/Contents/Resources/updater.icns` | The updater's window while an update installs | Kept: generic arrows |
| `toolkit/crashreporter/client/app/macos_app_bundle/Resources/crashreporter.icns` | The crash reporter on macOS | Kept: a generic bug on a screen |

## Out of scope: unreachable in Sval

| Asset | Where Firefox shows it | Why Sval does not |
|---|---|---|
| `browser/extensions/newtab/**` | New tab and Firefox Home | Removed (`remove-newtab.delete`) |
| `browser/components/topsites/**` | Default top sites | No default sites, and no Firefox Home (`app-sval-prefs.js`) |
| `browser/components/aboutwelcome/**` | Onboarding and what's new | Removed (`remove-messaging.delete`) |
| `browser/components/asrouter/**` | Firefox's messages | Removed (`remove-messaging.delete`) |
| `browser/themes/shared/app-marketplace-icons/**` | Mobile app store badges | Removed (`remove-messaging.delete`) |
| `browser/components/aboutlogins/content/icons/intro-illustration.svg` | A password-manager message | Removed (`remove-about-logins.delete`) |
| `toolkit/components/satchel/megalist/content/icons/cpm-fox-illustration.svg` | The sidebar's password list with no saved passwords | Removed (`remove-about-logins.delete`) |
| `browser/components/privatebrowsing/**` | about:privatebrowsing's promotions | Removed (`remove-private-browsing-promos.delete`) |
| `browser/themes/shared/privatebrowsing/fox-tail.svg` | about:privatebrowsing | Sval's private page replaces it (`jar.mn` override) |
| `browser/components/ipprotection/**` | Firefox's VPN | Locked off |
| `browser/components/aiwindow/**`, `browser/components/genai/**`, `browser/themes/shared/icons/smart-window*.svg` | AI window, chatbot and link previews | Removed (`remove-ai.delete`) |
| `toolkit/components/ml/**` | On-device AI models | Locked off (`browser.ml.enable`) |
| `browser/themes/shared/fxa/**`, `browser/base/content/logos/fxa-logo.svg` | Mozilla accounts, sync, send tab to device | `identity.fxaccounts.enabled` locked off |
| `browser/base/content/logos/monitor.svg`, `browser/base/content/logos/relay.svg`, `browser/base/content/logos/vpn-promo-logo.svg` | Settings promos | Locked off |
| `browser/base/content/logos/lockwise.svg`, `browser/base/content/logos/vpn.svg` | about:protections | Removed (`remove-about-protections.delete`) |
| `browser/themes/shared/preferences/monitor-logo.svg`, `browser/themes/shared/preferences/relay-logo.svg`, `browser/themes/shared/preferences/vpn-logo.svg`, `browser/themes/shared/preferences/mozilla-logo.svg`, `browser/themes/shared/preferences/solo-ai-logo.svg` | Settings, More from Mozilla and account | `browser.preferences.moreFromMozilla` locked off; the account groups and chatbot providers are hidden (`settings-hide-removed-features.patch`) |
| `browser/themes/shared/preferences/fox-ai.svg`, `browser/themes/shared/preferences/mozilla-16.svg`, `browser/themes/shared/preferences/thunderbird-color-16.svg`, `browser/components/preferences/more-from-mozilla-qr-code-simple.svg`, `toolkit/themes/shared/illustrations/shield-alert.svg`, `toolkit/themes/shared/illustrations/shield-check.svg` | Firefox's settings page: AI controls, More from Mozilla and the security card | Removed (`remove-firefox-settings-page.delete`) |
| `browser/components/controlcenter/content/assets/*.svg` | Breach alerts in the site information panel, and its Nova graphics | Breach alerts locked off; `browser.nova.enabled` is off |
| `browser/themes/shared/illustrations/tab-groups.svg` | Tab groups | Locked off |
| `browser/themes/shared/sidebar/foxy.svg` | Vertical tabs pin promo | Vertical tabs locked off |
| `browser/components/firefoxview/content/callout-tab-pickup*.svg`, `browser/components/firefoxview/content/synced-tabs-e*.svg`, `browser/themes/shared/icons/firefox-view.svg` | Firefox View | Removed (`remove-firefox-view.delete`) |
| `browser/themes/shared/profiler-popup-backdrop.png` | Profiler button | Locked off |
| `browser/components/contentsharing/**` | Content sharing | `browser.contentsharing.enabled` off |
| `toolkit/mozapps/defaultagent/**` | Default-browser notification | `default-browser-agent.enabled` locked off |
| `toolkit/components/normandy/**` | Heartbeat surveys | Removed (`remove-normandy.delete`) |
| `browser/fxr/**` | Firefox Reality | Not part of desktop |
| `browser/installer/linux/app/flatpak/**` | The Flatpak package | Sval ships a tarball, a .deb and an .rpm (`packaging/linux/`) |
| `other-licenses/7zstub/src/**` | 7-Zip's own icons and stubs, in the LZMA SDK source | Never built: the installer uses the prebuilt stub, in Sval's copy |

## Firefox and Mozilla in the text beside these images

Strings next to the images name the brand through `-brand-short-name`, which
is Sval. The rest name Mozilla where Mozilla is the subject, which is accurate
and stays:

| String | Where | Disposition |
|---|---|---|
| "violates Mozilla's policies" | Extensions menu, about:addons | Kept: addons.mozilla.org's policies, which govern Sval's extensions |
| "Official extension built by Mozilla", "Mozilla only recommends…" | about:addons badges | Kept: true of those extensions |
| "the Mozilla CA store" | Certificate error page | Kept: Sval uses Mozilla's CA store |
| `firefox-ai-controls` | Settings, AI controls "Learn more" | A URL slug under sval.app (`docs/outbound-links.md`), never shown |
