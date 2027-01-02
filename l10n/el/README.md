# Greek translation of Sval

Sval's Greek (`el`) text, which `scripts/build-langpack.py` combines with
Mozilla's Greek translation of Firefox to build the Greek language pack.
The `.ftl` files mirror `en-US`: the same file names and message ids as
`chrome/browser/components/sval/locales/en-US/` and Sval's `brand.ftl`.
An AI agent wrote the translations, following `GLOSSARY.md`.
Each `<file>.source.json` records the English a message was translated from:
`scripts/build-langpack.py --stamp` writes it, and `--check` lists the
messages that are missing, stale or obsolete (see the script's `--help`).
A stale message shows in English until it is translated again.
To correct a translation, send a merge request that changes the message here.
`firefox/browser/langpack-metadata.ftl` credits Mozilla's Greek translators,
whose text the pack holds.
