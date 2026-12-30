# Sval in other languages

**Status:** Approved, being built.
**Date:** 2026-12-30
**Author:** John Postlethwait
**Builds on:** the browser spec §10.9 (the hosts Sval contacts).

## 1. What this is

Sval's UI is shown in the user's language. English ships inside the app.
Every other language is a language pack that Sval downloads from
`download.sval.app`, where the release's other files are.

The work has five parts, built in this order:

1. Sval's own text moves out of code into Fluent files (§2).
2. The Firefox messages Sval reworded get ids of their own (§3).
3. The release builds a language pack per language, and Sval installs and
   updates them (§4 to §6).
4. First run opens on the choice of language (§7).
5. The first languages are translated (§8).

Statements marked **(check)** come from reading Gecko's code and are tested
before code depends on them.

## 2. Sval's text lives in Fluent files

Fluent is Gecko's own system for UI text. A message has an id and a value in
a `.ftl` file, and takes variables, plurals and grammatical cases per
language. A language that lacks a message shows the English one, message by
message.

- **Where.** `chrome/browser/components/sval/locales/en-US/<area>.ftl`,
  one file per area of the UI, packaged as `sval/<area>.ftl`. A message's
  id opens with its area: `downloads-status-paused`.
- **Reading a message in script.** `SvalText.sys.mjs`'s `textFrom(file)`
  gives a function that formats a message at once:

      const text = textFrom("sval/downloads.ftl");
      row.textContent = text("downloads-status-paused", { transfer });

  Sval builds most of its UI in script and measures it in the same turn,
  so the string can't arrive a frame later, as `document.l10n`'s does.
- **Reading a message in markup.** A chrome document's own markup names its
  message with `data-l10n-id`, as Gecko's does.
- **Changing the language restarts Sval.** A string read in script stays
  in the language it was read in. The restart brings back the windows and
  tabs, as an update's does.
- **A sentence is one message.** Code never joins translated pieces into a
  sentence or changes a piece's capitals, because another language orders
  and inflects the words differently. A value goes in as a variable. A
  count goes in as a number, so that a language picks its plural form.
- **Sval's name comes from the brand's terms**, `{ -brand-short-name }`,
  as in Gecko's files.
- **A comment says what a translator can't see:** where the text shows,
  what each variable holds, and which other message a quoted label is.
- **What stays in code:** log lines and errors nobody reads in the UI, and
  the text Sval gives an AI app through `sval-mcp`, which the app's model
  reads.

`sval/code-text` (Sval's ESLint plugin) fails a script that holds UI text.
The files not yet moved are in the plugin's baseline, which only shrinks.

Gecko's pseudo-languages test the result (`intl.l10n.pseudo`): `accented`
shows every Fluent message with accents, so text still in code stands out
as plain, and `bidi` mirrors the UI for right-to-left work (§9).

## 3. Firefox's messages

Mozilla's translations cover the Firefox messages Sval left alone: about
14,600 in the patched tree, against 56 Sval reworded and 80 it added. The
release takes them from Mozilla's `firefox-l10n` repository at the revisions
`browser/locales/l10n-changesets.json` pins for the ESR Sval is built on.
They are MPL 2.0.

A message Sval rewords gets a new id in the patch that rewords it. Under
its old id a language pack would show Mozilla's translation of the old
meaning. Under a new id the message shows in English until Sval's own
translation exists. Sval's translations of these and of the messages it
added live with Sval's other translations (§8).

## 4. A language pack

One language pack per language per release. It is Gecko's language pack
add-on: Mozilla's translations of the messages Sval keeps, with Sval's
translations of its own. The release builds each from source, and a pack
works with the one Sval version it was built for.

    download.sval.app/langpacks/<version>/<locale>.xpi
    download.sval.app/langpacks/<version>/packs.json
    download.sval.app/langpacks/<version>/packs.json.sig

`packs.json` lists the release's languages, each with its name in that
language and its pack's SHA-256. The release signs it, and Sval checks the
signature against a public key in the build before it trusts a line of it.
A signed list, rather than hashes inside the build, lets a running Sval
fetch the next version's pack before an update (§6). Like every release
file, a pack is never replaced: a corrected translation ships in the next
release.

Sval installs a pack with `AddonManager.getInstallForURL` and the list's
hash, and installs a language pack from nowhere else. **(check)** that the
add-on manager accepts a pack without Mozilla's signature when
`extensions.langpacks.signatures.required` is false, and that no page or
file can then install one.

## 5. What a download tells the host

Fetching a pack tells `download.sval.app` which language the user chose and
which version of Sval they run. Sval fetches one only after the user has
picked a language. `scripts/network-contact/allowed-hosts.txt` and the
browser spec §10.9 say so.

Sval's language changes nothing a site can see. `Accept-Language`,
`navigator.languages` and the JS locale follow Website language and the
fingerprinting settings alone. **(check)** that a language pack's
`intl.accept_languages` doesn't reach them.

## 6. Updates

An update that is ready waits while Gecko fetches the new version's pack
(`AddonManager.stageLangpacksForAppUpdate`, `app.update.langpack.enabled`),
pointed at Sval's list in place of Mozilla's add-on site. If the pack
can't be fetched in time the update goes ahead, the messages the old pack
lacks show in English, and Sval fetches the pack once it is running.

## 7. First run

First run opens on the choice of language: the release's languages, with
the operating system's selected. Sval asks before it builds the window
behind first run, so nothing has been read in English and the choice needs
no restart. Continuing downloads the pack, and every later step shows in
that language. With no connection first run goes on in
English, and Sval fetches the pack when it can and offers the restart.
Settings › General › Sval's language holds the same list.

## 8. Translations

An agent translates Sval's own messages, and the Firefox messages Sval
reworded or added. They live in `l10n/<locale>/`, in files that mirror
`en-US`. A check fails a release in which a language lacks a message or
holds one whose English has changed since it was translated. A correction
is a merge request like any other change.

The first languages, all ones Mozilla ships: German, French, Spanish
(Spain), Spanish (Mexico), Portuguese (Brazil), Italian, Dutch, Polish,
Russian, Ukrainian, Japanese, Chinese (Simplified), Chinese (Traditional),
Korean, Turkish, Indonesian, Swedish, Czech, Hungarian and Greek.

## 9. Right-to-left

Arabic and Hebrew follow the first languages. Sval's CSS uses logical
properties, and the rules that still name left or right are fixed as their
area's text moves to Fluent. The `bidi` pseudo-language shows each area
mirrored.

## 10. Outside this spec

- **The iPhone app.** Apple requires an app's translations inside the app,
  so it gets a string catalog as work of its own.
- **The website, the docs and the release notes.**
