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
2. A pack leaves out Mozilla's translation of any Firefox message whose
   English Sval changed (§3).
3. The release builds a language pack per language, and Sval installs and
   updates them (§4 to §6).
4. A new profile opens on the choice of language, and Settings offers the
   same choice (§7).
5. The first languages are translated (§8).

What this spec says of Gecko comes from reading its code. A statement is
tested before code depends on it.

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
- **A page's language and direction come from Fluent.** Gecko writes the
  app's language and direction on the root of a document that links a
  Fluent file (`DocumentL10n::InitialTranslationCompleted`). Every page of
  Sval's links one, a page whose text is all set by script included, and
  none writes `lang`, `xml:lang` or `dir` on its root. `xml:lang` would
  hide the language Gecko writes (`nsIContent::GetLang`).
  `about:agentblocked` alone says `lang="en"`: its text is English in
  every language, because an AI app's model reads it.
- **A change of language shows at once, with no restart.** `text(id)`
  answers in the language Sval is in when it is called, and Gecko
  translates `data-l10n-id` markup again itself. A string read in script
  stays in the language it was read in, so whatever keeps one on show past
  the turn it was read in reads it again when the language changes:
  `onLanguageChange(owner, redraw)` runs `redraw` once every
  `Localization` has changed (`intl:app-locales-changed`). Code keeps a
  message's id and arguments, never its text: a table of formatted strings
  made as a script loads is a function called at use. Text built each time
  a menu, popover or dialog opens needs nothing. Text stored as data, such
  as a Workspace's name, stays as written.
- **Settings is built again in place.** Its scripts format the page's
  words as they build it, so on a change the Settings page loads again in
  its tab (`SvalSettingsReload`): a picture of the page as it was covers
  the new document from its first frame until the page is built, on the
  same category and page, scrolled as far, with the same Advanced open and
  the focus on the same control. A search, text typed and not saved, and
  status lines go.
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

Mozilla's translations cover the Firefox messages Sval left alone. The
release takes them from Mozilla's `firefox-l10n` repository at the revision
`browser/locales/l10n-changesets.json` pins for the ESR Sval is built on.
They are MPL 2.0.

A message whose English Sval changed takes no translation from Mozilla,
which would say what the message used to mean. Sval's patches reword such a
message under its own id, so `scripts/build-langpack.py` finds them itself:
it compares each en-US file of the patched tree with Mozilla's, entry by
entry. What it does with a changed or added entry depends on what falls back:

- **A Fluent message** is left out of the pack. Fluent then shows the
  app's English for that one message.
- **A Fluent term** is written in English. A term has no fallback, and a
  translated message that names a missing term shows the bare reference.
- **A `.properties` key** is written in English. A string bundle has no
  fallback per key, and a missing key throws.

A translation of Mozilla's that names Firefox or Mozilla where the English
names neither is withheld the same way. Sval's own translation of any of
these, where it has one, takes the English's place (§8).

## 4. A language pack

One language pack per language per release, built by
`scripts/build-langpack.py` from the patched tree, Mozilla's translations
and Sval's own. It is Gecko's language pack add-on, laid out as Mozilla's
own build lays one out (`mozbuild.jar`, `langpack_manifest.py`), and the
same inputs give the same bytes.

- **Its id is Sval's**, `langpack-<locale>@sval.app`, and it names no
  update address. Under Mozilla's id, Firefox's add-on site would offer
  Mozilla's pack as an update.
- **It holds every file the app has in English.** A `Localization` whose
  file is missing for a language shows nothing of that language, so an area
  Sval has not translated is an empty file, and Fluent falls back message
  by message.
- **Its branding is Sval's.** Mozilla's `brand.ftl` never reaches a pack.
- **It runs in the release it was built for, and no other.** Gecko checks
  a pack against the ESR's version, which every Sval release on that ESR
  shares, so Gecko alone would run a pack built for another release, and
  that pack would lack the `.properties` keys the release added. The
  add-on manager keeps the release with the pack (below) and turns off a
  pack of another release, at the first start of another build and before
  any window opens. Sval then runs in English and fetches its own release's
  pack (§6).

The release publishes the packs with a list of them:

    download.sval.app/langpacks/<version>/<locale>.xpi
    download.sval.app/langpacks/<version>/packs.json
    download.sval.app/langpacks/<version>/packs.json.sig

`packs.json` names the release and, for each pack, its language, file,
size and SHA-256. A language's name in that language comes from Gecko
(`mozIntl.getLocaleDisplayNames`).

`packs.json.sig` is a signature over the list's bytes by the key that signs
Sval's updates: RSA with PKCS #1 v1.5 padding and SHA-384, the raw bytes
that `openssl dgst -sha384 -sign` writes. Whoever holds that key can
already replace the whole app, so a key of the list's own would add a
secret to protect and nothing to trust. The build packages the two
certificates its updater is compiled with (`release_primary.der`,
`release_secondary.der`), and `SvalLanguages.sys.mjs` takes each one's
public key (`nsIX509Cert.subjectPublicKeyInfo`) and checks the signature
with WebCrypto before it reads the list. Either key may have signed, as
with an update. A signature over a list can't pass as an update's, or an
update's as a list's: the bytes an update's signature covers begin with
`MAR1`, which the updater requires and no JSON begins with. A list that
fails the check, names another release or is malformed is refused whole.
Sval installs a pack with
`AddonManager.getInstallForURL` and the list's hash, with no prompt. A
signed list, in place of hashes inside the build, lets a running Sval fetch
the next version's pack before an update (§6). Like every release file, a
pack is never replaced: a corrected translation ships in the next release.

Gecko refuses a language pack Mozilla has not signed
(`extensions.langpacks.signatures.required`), and in Sval no pref, policy
or profile turns that off. Sval's packs pass in one way
(`language-packs-from-sval.patch`):

- **The mark.** When a download ends, the add-on manager has the file's
  SHA-256 (`AddonInstall.loadManifest`). A language pack with an
  `@sval.app` id whose hash `SvalLanguages` took from a verified list, and
  asked the add-on manager to install, gets a mark: that hash and the
  list's release. The mark stands in for the signature. Any other unsigned
  pack is refused as before, whoever offers it: a page, a file, a policy, or
  a file left in the profile.
- **Where it is kept.** In the add-on database, with the pack's other
  metadata, and with a staged pack's until the restart into an update
  installs it (§6). A pack
  the database has no mark for is unsigned.
- **When it is checked again.** A staged pack keeps its mark only if the
  file still has the mark's hash when the restart installs it
  (`installStagedAddon`), and so does an installed pack each time Gecko
  checks every add-on's signature, once a day (`verifySignatures`).
- **The release.** A marked pack counts as signed only in the release its
  mark names (`isCorrectlySigned`). Gecko weighs each add-on again when the
  application's version changes, and a Sval release keeps its ESR's
  version, so in Sval a new build does the same (`checkForChanges`).
- **No update check.** A marked pack can't be upgraded by an update check,
  so Gecko never asks Mozilla's add-on site about one.

## 5. What a download tells the host, and what sites see

Fetching a pack tells `download.sval.app` which language the user chose and
which version of Sval they run. Sval fetches one only after the user has
picked a language. The two places that offer the choice (§7) fetch the
release's list first, which tells the host the version alone: first run,
and Settings › General when it is opened. A
release's files are never replaced, so Sval asks for a list once while it
runs. `scripts/network-contact/allowed-hosts.txt` and the browser spec
§10.9 say so.

Gecko derives `Accept-Language` and `navigator.languages` from the app's
language while Website language has no value of its own
(`LocaleService::GetAcceptLanguages`). Sval gives Website language its
value before the app's language changes, so that the change by itself
shows a site nothing.

## 6. Updates

An update that is ready waits while Gecko stages the new version's packs
(`UpdateService`'s `_startLangPackUpdates`, `app.update.langpack.enabled`).
Gecko's step asks each pack's update address, and Sval's packs have none.
The update's `displayVersion` in `update.xml` is the new Sval version, and
for each of Sval's packs `AppUpdate.stageLangpackUpdates` takes that
version's pack from its signed list and stages it as Gecko stages its own.
The restart into the update installs it, so the update starts in the user's
language.

If the pack can't be fetched within Gecko's wait
(`app.update.langpack.timeout`) the update goes ahead and Sval starts in
English, because the pack it has is the last release's. Once running, Sval
installs its own release's pack (`ensureCurrent`). The user's language is
still the one asked for, so Sval changes to it as the pack starts, with no
restart (§2).

## 7. Choosing the language

Two places offer the release's languages, each by its name in that
language, English first and the rest by name: first run's opening screen,
and Settings › General › Sval's language. English needs no pack. The rest
come from the release's signed list (`SvalLanguages.languages`).

In both, choosing a language downloads its pack and Sval is in the
language at once (`SvalLanguages.setLanguage`), with no restart:

- **The pack is in place before the language is asked for.** An install
  ends once the pack has started (`AddonInstall`'s `_startupPromise`),
  which registers its text (`Langpack.startup`). `setLanguage` then sets
  `intl.locale.requested`, and Gecko changes the app's language in the
  same turn (`LocaleService::RequestedLocalesChanged`). A language asked
  for while its text is missing changes nothing until the text arrives,
  when Gecko negotiates again (`LocaleService::SetAvailableLocales`).
- **Every process follows.** The parent sends the new language to each
  content process, which sends `intl:app-locales-changed` there too
  (`ContentChild::RecvUpdateAppLocales`).
- **A download that fails changes nothing.**

### In first run

First run opens in the language Sval starts in. Its opening screen has a
language button, which lists the release's languages. The button is left
out when the list can't be had or holds one language.

- **Choosing one** downloads its pack, with its progress, and first run
  shows in the language at once, on the screen it was on.
- **A download that fails** says so in one line, and first run stays in
  the language it was in, with the button to choose again.
- **The choice is Website language too.** `setLanguage` gives Website
  language no value here (`sitesFollow`), so Gecko derives
  `Accept-Language` from the language chosen (§5).

### In Settings

Settings › General › Sval's language is a menu of the same list, with the
user's language selected.

- **Choosing a language** downloads its pack, with the share done under
  the menu. Sval is in the language once the download ends, and the
  Settings page with it (§2). A change here leaves Website language as it
  was (§5).
- **A download that fails** leaves the language as it was and says so in
  one line, with Try again.
- **A list that can't be fetched** leaves the card naming the language
  Sval is in, with one line and Try again. A release with no packs names
  English alone.

## 8. Translations

An agent translates Sval's own messages, and the Firefox messages §3
withholds. Sval's are in `l10n/<locale>/<area>.ftl`, mirroring `en-US`, and
Firefox's in `l10n/<locale>/firefox/`, at the path Mozilla's repository
gives the file. Beside each file, `<file>.source.json` holds a hash of the
English each message was translated from (`build-langpack.py --stamp`). A
build leaves out a translation whose English has changed since, and
`--check --strict` fails a release in which a language lacks a message or
holds a stale one. A correction is a merge request like any other change.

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
