#!/usr/bin/env python3
# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store
# Copyright 2026 Ellm Tree, Inc.
"""Build one language's pack for a Sval release, and check its translations.

    python3 -I scripts/build-langpack.py --tree build/firefox --locale de \\
        --l10n-base <firefox-l10n checkout> --version 0.1.0-rc.18 --out <dir>
    python3 -I scripts/build-langpack.py --tree build/firefox --check [--strict] \\
        [--locale de] [--l10n-base <firefox-l10n checkout>]
    python3 -I scripts/build-langpack.py --tree build/firefox --stamp --locale de
    python3 -I scripts/build-langpack.py --list <dir>/packs.json

A pack is Gecko's language pack add-on. It holds Mozilla's translations of
the Firefox messages Sval left alone and Sval's translations of the rest:
Sval's own files, the Firefox messages a patch reworded or added, and the
ones Mozilla's translation names Firefox in where the English doesn't. The
tree is the patched one (run scripts/sync-files.sh first), and it supplies
Mozilla's own Python, which does the work: moz.l10n merges a locale against
en-US, mozbuild.jar lays the files out as each locale jar.mn says, and
langpack_manifest.py writes the manifest.

Sval's translations live in l10n/<locale>/:

    <area>.ftl, brand.ftl   Sval's own files, named as in en-US
    firefox/<path>          a Firefox file, at its path in Mozilla's
                            firefox-l10n, holding the messages Sval
                            translates itself
    <file>.source.json      for each of those, each message's id and a hash
                            of the English it translates; --stamp writes it

Any other file there, such as a glossary, is the translators' own and is
ignored.

A message whose English differs from its stamp is stale and stays out of the
pack, as does one en-US lacks. A message with no translation shows in
English. --check names the missing, stale and obsolete ones, and needs
--l10n-base to know what Mozilla's translators wrote.

The pack is the same bytes for the same inputs on one machine: entries are
sorted and dated 1980. Another zlib may compress them differently.
"""

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
LICENSE = (
    "# SPDX-License-Identifier: AGPL-3.0-only WITH AdditionRef-sval-app-store\n"
    "# Copyright 2026 Ellm Tree, Inc.\n"
)
# The directories whose jar.mn a pack is built from, each with the pack
# directory its files go under: the ones `l10n-%` visits in
# browser/locales/Makefile.in and toolkit/locales/Makefile.in, with Sval's
# branding as MOZ_BRANDING_DIRECTORY, and Sval's own messages. "browser" is
# the DIST_SUBDIR that browser/moz.build and devtools/moz.build set.
JAR_DIRS = {
    "netwerk/locales": "",
    "dom/locales": "",
    "security/manager/locales": "",
    "toolkit/locales": "",
    "devtools/shared/locales": "browser",
    "devtools/client/locales": "browser",
    "devtools/startup/locales": "browser",
    # Mozilla's build visits this one for en-US alone, so Mozilla's packs lack
    # its one English file, and the Localization that names the file shows
    # no translation at all (l10nregistry's `bundle_from_order`).
    "devtools/server": "browser",
    "browser/locales": "browser",
    "browser/branding/sval/locales": "browser",
    "browser/components/sval/locales": "browser",
}
# Sval's own Fluent directories, each with where its jar.mn puts the files in
# a pack. Their jar.mn entries name en-US itself, so a pack gets the English
# files until `build` replaces them.
SVAL_DIRS = {
    "browser/components/sval/locales/en-US": "browser/localization/{locale}/sval",
    "browser/branding/sval/locales/en-US": "browser/localization/{locale}/branding",
}
# Mozilla's translations that no jar.mn above takes, by their path in
# firefox-l10n: the Windows installer's and the updater's text, and Firefox's
# names. Left unmerged, they can't reach a pack, and --check asks for no
# translation of them.
NOT_PACKED = ("browser/installer/", "browser/updater/", "browser/branding/")
NAMES = re.compile("Firefox|Mozilla")
# Mozilla's translators of a language, credited by name.
CREDITS = "browser/langpack-metadata.ftl"
# The formats a translation under l10n/<locale>/ is in. A locale's directory
# also holds what its translators wrote for each other, which --check passes
# over.
TRANSLATIONS = (".ftl", ".properties")
# What `package-langpack-%` in toolkit/locales/l10n.mk zips, and leaves out.
PACK_DIRS = ("browser", "chrome", "localization")
PACK_SKIPS = (".manifest", ".js", ".ini")


def use_mozilla_python(tree):
    """Put the Python the tree's build runs on the path, as mach does."""
    # A compiled module written beside its source would change a tree this
    # script only reads.
    sys.dont_write_bytecode = True
    for site in ("mach", "build"):
        for line in (tree / "python/sites" / f"{site}.txt").read_text().splitlines():
            kind, _, path = line.partition(":")
            # build/ holds `buildconfig`, which runs the tree's mozconfig and
            # wants an objdir. Preprocessor does without it when the import
            # fails.
            if kind in ("pth", "vendored") and path != "build":
                sys.path.append(str(tree / path))
    global Entry, Resource, Section, UnsupportedFormat, L10nConfigPaths
    global parse_resource, serialize_resource, write_target_file
    from moz.l10n.bin.build import write_target_file
    from moz.l10n.formats import UnsupportedFormat
    from moz.l10n.model import Entry, Resource, Section
    from moz.l10n.paths.config import L10nConfigPaths
    from moz.l10n.resource import parse_resource, serialize_resource


def git(tree, *args):
    return subprocess.run(
        ["git", "-C", str(tree), *args], check=True, capture_output=True
    ).stdout


def pristine_ref():
    """The Mozilla commit scripts/apply-patches.sh resets the tree to."""
    return re.search(r"^UPSTREAM_REF=(\S+)", (REPO / "upstream.txt").read_text(), re.M)[1]


def entries(resource):
    return {
        section.id + entry.id: entry
        for section in resource.sections
        for entry in section.entries
        if isinstance(entry, Entry)
    }


def serialized(resource):
    return "".join(serialize_resource(resource, trim_comments=True))


def resource_of(format, keyed):
    sections = {}
    for key, entry in keyed.items():
        sections.setdefault(key[: -len(entry.id)], []).append(entry)
    return Resource(format, [Section(id, found) for id, found in sections.items()])


class Source:
    """One en-US file that a pack carries.

    `mozilla` is its path in a locale's firefox-l10n checkout, None for a
    file of Sval's. `sval` is its path under l10n/<locale>/. `ours` holds the
    ids Mozilla has no translation of the present English for, None when the
    format is one moz.l10n can't read. `changed` says the file differs from
    Mozilla's.
    """

    def __init__(self, path, mozilla, sval, pristine):
        self.path, self.mozilla, self.sval = path, mozilla, sval
        self.changed = pristine != path.read_bytes()
        try:
            self.resource = parse_resource(str(path))
        except UnsupportedFormat:
            self.resource = self.ours = None
            return
        self.english = mine = entries(self.resource)
        if not self.changed:
            self.ours = set()
        elif pristine is None:
            self.ours = set(mine)
        else:
            theirs = entries(parse_resource(self.resource.format, pristine))
            self.ours = {
                key
                for key, entry in mine.items()
                if key not in theirs
                or (entry.value, entry.properties)
                != (theirs[key].value, theirs[key].properties)
            }

    def english_hash(self, key):
        """What a stamp records of a message: its English, less its comment."""
        entry = self.english[key]
        bare = Entry(entry.id, entry.value, entry.properties)
        text = serialized(resource_of(self.resource.format, {key: bare}))
        return hashlib.sha256(text.encode()).hexdigest()[:16]

    def mozilla_entries(self, base, locale):
        """Mozilla's translations of this file, by id."""
        path = base / locale / self.mozilla if base and self.mozilla else None
        if self.ours is None or not (path and path.exists()):
            return {}
        return entries(parse_resource(str(path)))

    def needed(self, mozilla):
        """The ids of this file that only Sval can translate.

        Beside `ours`, those are the messages where a translator wrote
        Firefox's or Mozilla's name and the English has neither: Sval ships
        neither name as its own. The file that credits Mozilla's translators
        names them, and keeps its credit.
        """
        if self.mozilla == CREDITS:
            return self.ours

        def named(entry):
            return NAMES.search(serialized(resource_of(self.resource.format, {(): entry})))

        return self.ours | {
            key
            for key, entry in mozilla.items()
            if key in self.english and named(entry) and not named(self.english[key])
        }

    def translations(self, l10n, locale, needed):
        """Sval's translations of this file: (fresh, missing, stale, obsolete).

        `fresh` maps an id to its entry, and the rest are sets of ids.
        `needed` is what `self.needed` gave. Sval may translate any message of
        the file, and its translation is used in place of Mozilla's.
        """
        path = l10n / locale / self.sval
        if not path.exists():
            return {}, needed, set(), set()
        stamp_path = path.with_name(path.name + ".source.json")
        stamps = json.loads(stamp_path.read_text()) if stamp_path.exists() else {}
        theirs = entries(parse_resource(str(path)))
        fresh = {
            key: entry
            for key, entry in theirs.items()
            if key in self.english
            and stamps.get(" ".join(key)) == self.english_hash(key)
        }
        return (
            fresh,
            needed - set(theirs),
            (set(self.english) & set(theirs)) - set(fresh),
            set(theirs) - set(self.english),
        )

    def write(self, target, mozilla_base, l10n, locale):
        """Write this file as the pack carries it for `locale`."""
        target.parent.mkdir(parents=True, exist_ok=True)
        theirs = mozilla_base / locale / self.mozilla if self.mozilla else None
        if self.resource is None:
            # A file with no messages to tell apart is Mozilla's translation
            # only while the English is Mozilla's.
            use = theirs if theirs.exists() and not self.changed else self.path
            target.write_bytes(use.read_bytes())
            return
        kept = self.mozilla_entries(mozilla_base, locale)
        needed = self.needed(kept)
        fresh = self.translations(l10n, locale, needed)[0]
        # A Fluent term has no fallback: a message of the locale that names a
        # term the locale lacks shows the reference itself (fluent-bundle's
        # `write_ref_error`). So a term Sval has no translation of goes in as
        # English. A message that is left out shows the app's English one,
        # and `write_target_file` fills a key of any other format from en-US.
        merged = {
            **{key: entry for key, entry in kept.items() if key not in needed},
            **{key: self.english[key] for key in needed if key[-1].startswith("-")},
            **fresh,
        }
        localized = target.with_name("localized-" + target.name)
        localized.write_text(serialized(resource_of(self.resource.format, merged)), encoding="utf-8")
        write_target_file(self.sval, self.resource, str(localized), str(target))
        localized.unlink()
        if not self.mozilla:
            target.write_text(LICENSE + target.read_text(encoding="utf-8"), encoding="utf-8")


def sources(tree, ref):
    """Every en-US file a pack is merged from, Mozilla's then Sval's."""
    # One listing of Mozilla's commit answers "is this file Mozilla's, as
    # Mozilla wrote it" for each file without a git process apiece.
    blobs = {}
    for line in git(tree, "ls-tree", "-r", "-z", ref).decode().split("\0")[:-1]:
        meta, path = line.split("\t", 1)
        blobs[path] = meta.split()[2]
    algorithm = git(tree, "rev-parse", "--show-object-format").decode().strip()

    def pristine(path):
        rel = path.relative_to(tree).as_posix()
        data = path.read_bytes()
        mine = hashlib.new(algorithm, b"blob %d\0" % len(data) + data).hexdigest()
        if rel not in blobs:
            return None
        return data if blobs[rel] == mine else git(tree, "show", f"{ref}:{rel}")

    paths = L10nConfigPaths(str(tree / "browser/locales/l10n.toml"))
    paths.base = base = os.path.join(os.sep, "l10n")
    paths.locales = None
    found = []
    for source, template in paths.all():
        mozilla = Path(os.path.relpath(template.format(locale="x"), os.path.join(base, "x"))).as_posix()
        if not mozilla.startswith(NOT_PACKED):
            path = Path(source)
            found.append(Source(path, mozilla, f"firefox/{mozilla}", pristine(path)))
    names = {}
    for directory in SVAL_DIRS:
        for path in sorted((tree / directory).glob("*.ftl")):
            if path.name in names:
                sys.exit(f"error: {path} and {names[path.name]} would share l10n/<locale>/{path.name}")
            names[path.name] = path
            found.append(Source(path, None, path.name, None))
    return sorted(found, key=lambda source: source.sval)


def pack_version(version):
    """Sval's version as four integers that order as Sval's versions do.

    The manifest schema's `versionString` format warns about anything else. A
    candidate's last number is its own, and a release's is the largest the
    format allows, so a release follows its candidates.
    """
    match = re.fullmatch(r"(\d+\.\d+\.\d+)(?:-rc\.(\d+))?", version)
    if not match:
        sys.exit(f"error: {version} is neither X.Y.Z nor X.Y.Z-rc.N")
    return f"{match[1]}.{match[2] or 999999999}"


def build(args):
    from mozbuild.action import langpack_manifest
    from mozbuild.jar import JarMaker

    tree, locale = args.tree, args.locale
    with tempfile.TemporaryDirectory() as scratch:
        merged, stage = Path(scratch, "merge"), Path(scratch, "stage")
        found = sources(tree, args.pristine)
        for source in found:
            if source.mozilla:
                source.write(merged / source.mozilla, args.l10n_base, args.l10n, locale)
        for directory, subdir in JAR_DIRS.items():
            maker = JarMaker(outputFormat="flat")
            maker.pp.context["AB_CD"] = locale
            maker.topsourcedir = str(tree)
            maker.l10nbase = str(merged)
            maker.relativesrcdir = directory
            # The stage's root manifest reaches a subdirectory's through this
            # entry, and `parse_chrome_manifest` follows it. The id reaches no
            # file of the pack.
            maker.rootManifestAppId = "sval" if subdir else None
            maker.makeJar(str(tree / directory / "jar.mn"), str(stage / subdir))
        for source in found:
            if not source.mozilla:
                directory = SVAL_DIRS[source.path.parent.relative_to(tree).as_posix()]
                target = stage / directory.format(locale=locale) / source.path.name
                source.write(target, args.l10n_base, args.l10n, locale)

        chrome = []
        langpack_manifest.parse_chrome_manifest(str(stage / "chrome.manifest"), str(stage), chrome)
        major = (tree / "browser/config/version.txt").read_text().split(".")[0]
        # Mozilla's build date would make the version differ on every build.
        os.environ.pop("MOZ_BUILD_DATE", None)
        manifest = json.loads(
            langpack_manifest.create_webmanifest(
                locale,
                pack_version(args.version),
                f"{major}.0",
                f"{major}.*",
                "Sval",
                str(args.l10n_base),
                f"langpack-{locale}@sval.app",
                {},
                chrome,
            )
        )
        manifest["author"] = "Ellm Tree, Inc."
        # Gecko reads only the keys of `languages`, and the schema takes no
        # key it doesn't name, so this string is where the pack says which
        # Sval it was built for.
        manifest["languages"][locale]["version"] = args.version
        files = {"manifest.json": (json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()}
        for top in PACK_DIRS:
            for path in (stage / top).rglob("*"):
                if path.is_file() and not path.name.endswith(PACK_SKIPS):
                    files[path.relative_to(stage).as_posix()] = path.read_bytes()

    args.out.mkdir(parents=True, exist_ok=True)
    pack = args.out / f"{locale}.xpi"
    with zipfile.ZipFile(pack, "w") as archive:
        for name in sorted(files):
            info = zipfile.ZipInfo(name, (1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            # ZipInfo fills both of these in from the machine it runs on.
            info.create_system = 3
            info.external_attr = 0o644 << 16
            archive.writestr(info, files[name], compresslevel=9)
    print(f"{hashlib.sha256(pack.read_bytes()).hexdigest()}  {pack}")
    return 0


def locales(args):
    if args.locale:
        return [args.locale]
    return sorted(path.name for path in args.l10n.iterdir() if path.is_dir())


def check(args):
    found = sources(args.tree, args.pristine)
    known = {source.sval for source in found}
    failed = False
    for locale in locales(args):
        report = {"missing": [], "stale": [], "obsolete": []}
        for source in found:
            if source.ours is None:
                continue
            needed = source.needed(source.mozilla_entries(args.l10n_base, locale))
            _, *states = source.translations(args.l10n, locale, needed)
            for name, keys in zip(report, states):
                report[name] += [f"{source.sval}: {' '.join(key)}" for key in sorted(keys)]
        root = args.l10n / locale
        for path in sorted(root.rglob("*")) if root.is_dir() else []:
            rel = path.relative_to(root).as_posix()
            translation = rel.removesuffix(".source.json")
            if path.is_file() and translation.endswith(TRANSLATIONS) and translation not in known:
                report["obsolete"].append(rel)
        for name, lines in report.items():
            print(f"{locale}: {len(lines)} {name}")
            for line in lines:
                print(f"  {line}")
        failed = failed or bool(report["missing"] or report["stale"])
    return 1 if failed and args.strict else 0


def stamp(args):
    for source in sources(args.tree, args.pristine):
        path = args.l10n / args.locale / source.sval
        if source.ours is None or not path.exists():
            continue
        stamps = {
            " ".join(key): source.english_hash(key)
            for key in entries(parse_resource(str(path)))
            if key in source.english
        }
        path.with_name(path.name + ".source.json").write_text(
            json.dumps(stamps, indent=2, sort_keys=True) + "\n"
        )
    return 0


def write_list(target):
    """Write the list of the packs beside `target`, as the release signs it."""
    packs, versions = [], set()
    for pack in sorted(target.parent.glob("*.xpi")):
        with zipfile.ZipFile(pack) as archive:
            manifest = json.loads(archive.read("manifest.json"))
        locale = manifest["langpack_id"]
        versions.add(manifest["languages"][locale]["version"])
        data = pack.read_bytes()
        packs.append({
            "locale": locale,
            "file": pack.name,
            "size": len(data),
            "sha256": hashlib.sha256(data).hexdigest(),
        })
    if len(versions) != 1:
        sys.exit(f"error: the packs beside {target} are for {sorted(versions) or 'no version'}")
    listing = {"version": versions.pop(), "packs": packs}
    target.write_text(json.dumps(listing, indent=2, sort_keys=True) + "\n")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--tree", type=Path, help="the patched Gecko tree")
    parser.add_argument("--locale")
    parser.add_argument("--l10n-base", type=Path, help="a firefox-l10n checkout, holding <locale>/")
    parser.add_argument("--version", help="Sval's version, X.Y.Z or X.Y.Z-rc.N")
    parser.add_argument("--out", type=Path, help="where <locale>.xpi goes")
    parser.add_argument("--l10n", type=Path, default=REPO / "l10n", help="Sval's translations")
    parser.add_argument("--pristine", help="Mozilla's commit in the tree; upstream.txt's by default")
    parser.add_argument("--check", action="store_true", help="report each locale's translations")
    parser.add_argument("--strict", action="store_true", help="with --check, fail on missing or stale")
    parser.add_argument("--stamp", action="store_true", help="record the English each translation is of")
    parser.add_argument("--list", type=Path, metavar="PACKS_JSON", help="list the packs beside this file")
    args = parser.parse_args()

    if args.list:
        return write_list(args.list)
    needed = ["tree"] if args.check else ["tree", "locale"]
    if not (args.check or args.stamp):
        needed += ["l10n_base", "version", "out"]
    absent = [f"--{name.replace('_', '-')}" for name in needed if getattr(args, name) is None]
    if absent:
        parser.error(f"needs {', '.join(absent)}")
    args.tree = args.tree.resolve()
    args.pristine = args.pristine or pristine_ref()
    use_mozilla_python(args.tree)
    return check(args) if args.check else stamp(args) if args.stamp else build(args)


if __name__ == "__main__":
    sys.exit(main())
