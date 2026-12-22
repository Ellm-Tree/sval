# Sval for iPhone

The iPhone app is a SwiftUI browser on WKWebView. It syncs the same
Workspaces, groups, tabs, favorites, history, and settings as the desktop,
through the same shared folder. The sync engine is the Rust crate in
`engine/`, built natively with its `ffi` feature.

## Layout

- `Sval/`: the app's Swift code.
- `SvalTests/`: unit tests. `SvalUITests/`: UI tests that walk through the
  app in the simulator.
- `project.yml`: XcodeGen's description of the project. `Sval.xcodeproj`
  is generated from it.
- `build-engine.sh`: builds `mobile/sval-mobile` (the engine, the SMB
  connector, ad blocking, and site names) for the iPhone, its simulator, or
  both, and writes the Swift bindings to `Generated/`.
- `make-icons.sh`: writes `Generated/Icons.xcassets` and the app icon,
  `Generated/AppIcon.icon`, from the desktop's glyphs and brand art.
  XcodeGen runs it before it writes the project.
- `watch-log.sh`: follows the app's log on a connected iPhone.

`Generated/` is never committed.

## What you need

- Xcode, with the iOS simulator runtime that matches its SDK.
- XcodeGen: `brew install xcodegen`.
- Rust through rustup. `build-engine.sh` adds the iOS targets itself.
- To run on an iPhone: an Apple ID on Ellm Tree's team signed in to Xcode,
  and Developer Mode turned on in the iPhone's Settings › Privacy &
  Security.

## Build

From the repository's root:

    mobile/ios/build-engine.sh simulator   # after any change under engine/ or mobile/sval-mobile/
    (cd mobile/ios && xcodegen generate)   # after adding or removing a file

`build-engine.sh` builds for the slices it's given: `simulator`, `device`
for an iPhone, or both. The app builds only for the slices last built.

To build and run from Xcode, open `mobile/ios/Sval.xcodeproj`, choose the
iPhone or a simulator, and press Run.

## Install on an iPhone from the command line

Find the iPhone's identifier with `xcrun devicectl list devices`, and set
`DEVICE` to it. Then, in `mobile/ios`:

    ./build-engine.sh device
    xcodebuild -project Sval.xcodeproj -scheme Sval -destination "id=$DEVICE" \
      -derivedDataPath build -allowProvisioningUpdates build
    xcrun devicectl device install app --device "$DEVICE" build/Build/Products/Debug-iphoneos/Sval.app

Installing works over Wi-Fi once the iPhone has been paired with the Mac.

To judge how fast the app is, install a Release build in place of the
Debug build above. A Release build is what users get, with the engine built
as the App Store build is and the app's Swift code optimized.

    ./build-engine.sh --ship device
    xcodebuild -project Sval.xcodeproj -scheme Sval -configuration Release \
      -destination "id=$DEVICE" -derivedDataPath build -allowProvisioningUpdates build
    xcrun devicectl device install app --device "$DEVICE" build/Build/Products/Release-iphoneos/Sval.app

Use Debug to read the app's log with `watch-log.sh` or to open the demo
with the launch options, because a Release build writes no log file and
ignores the launch options.

## Upload to TestFlight

From the repository's root, with a build number higher than any uploaded
for the version in `project.yml`:

    mobile/ios/upload-testflight.sh 2

The script builds the engine, archives the app, and uploads it to App
Store Connect, signed with the Apple account signed in to Xcode. With
`ASC_KEY_PATH`, `ASC_KEY_ID` and `ASC_ISSUER_ID` set, it signs with that
App Store Connect API key instead. The build appears in App Store
Connect's TestFlight tab once Apple has processed it.

Release builds come from CI instead: CI builds the app unsigned with
`archive-unsigned.sh`, and the owner's release repository signs and
uploads it.

## Release the iPhone app

The iPhone app has version numbers of its own, starting at 0.1.0. A desktop
`v*` tag never releases the iPhone app. An `ios-v<version>` tag does, and
only maintainers can push one.

1. For every version after the first on the App Store, add the version's
   "What's New" text as `mobile/ios/whats-new/<version>.txt`. Write plain
   text, at most 4,000 characters, following `docs/writing-style.md`'s
   release notes rules, and merge the file. Without the file, type the text
   in App Store Connect before you submit.
2. Push the tag on a commit on `main`, such as `ios-v0.1.1`.
3. Once the release's text says the build is ready to submit, select **Add
   for Review** in App Store Connect, then **Submit to App Review**.
4. Once Apple approves the version, select **Release This Version**.
5. Within a day, the website's scheduled rebuild opens the docs gated on
   `ios-<version>`. To open them at once, dispatch `website.yml` on `main`.
   Then the website build fails on every pull request until a pull
   request removes those gates (`docs/writing-style.md`, "Website text
   for an unreleased feature"), so open that pull request straight away.

Between steps 2 and 3, CI's `ios-build.yml` builds the tag's commit,
unsigned, in about twenty minutes once the Mac runner is free. Within five
minutes of the build finishing, the release repository signs the build with
the tag's version and the next build number. The release repository then
uploads the build to App Store Connect and waits for Apple to accept the
build into TestFlight. Then the release repository creates App Store
version `<version>`, or renames the version being prepared. It attaches the
build and sets "What's New" from the file. A release named "Sval for iPhone
`<version>`" on this repository records the upload, and the release's text
says how the upload ended.

If something fails:

- **The build fails in CI.** Re-run the `ios-build.yml` job, or delete the
  tag and push it again on a commit with the fix. No newer `ios-v*` tag
  uploads until then. A tag on a commit off `main` always fails, so delete
  that tag.
- **The upload fails.** The release's text says so, and the release
  repository doesn't try the upload again. Delete the release, and the
  release repository uploads the tag again within five minutes.
- **The version is already in review or on the App Store.** That version
  can't take a new build, so tag a new version.

`MARKETING_VERSION` in `project.yml` is the version of builds made from
`main` without a tag, which the release repository can upload to TestFlight
for testing.

## Read the app's log

The app logs to the system's log under the subsystem `app.sval.ios`. A
Debug build also writes the same lines to `Library/Caches/diagnostics.log`
in its container (`Diagnostics.swift`). The log never names a page, a site,
or a Workspace. The app logs any line that only private browsing causes at
the debug level and leaves that line out of the file, so iOS keeps the line
in memory only.

Every build keeps a line for each change to the Workspaces and the pins in
`Library/Caches/tree.log`. A change this phone made names the code that
asked for the change, and a change a sync brought in names the device that
made the change. The file holds only node ids, device ids, and operations,
and moves to `tree-old.log` past a megabyte. Copy `tree.log` off the phone
with:

    xcrun devicectl device copy from --device "$DEVICE" \
      --domain-type appDataContainer --domain-identifier app.sval.ios \
      --source Library/Caches/tree.log --destination tree.log

To launch the app and follow its log:

    mobile/ios/watch-log.sh "$DEVICE" phone.log --launch

The script copies the log every 10 seconds and appends what's new to
`phone.log`. It never exits. While the iPhone is locked, the script waits
and tries again. You don't need to restart the script after the phone
sleeps. Without `--launch`, it follows the log of the app already running.

## Test

The unit and UI tests run in the simulator:

    xcrun simctl create sval-test "iPhone 17 Pro"
    xcodebuild test -project Sval.xcodeproj -scheme Sval \
      -destination 'platform=iOS Simulator,name=sval-test'

To save a screenshot at each step of the UI tests, set
`TEST_RUNNER_SVAL_SHOTS` to a folder. Add
`-only-testing:SvalUITests/WalkthroughTests/<test>` to run one test.

The UI tests open the app with `-svalDemo`. A folder inside the app stands
in for the shared folder. The first launch fills that folder with sample
Workspaces, so you don't need an account or a computer.

A test's wait sleeps between its checks, as `AppHarness.until` does,
because a wait that spins on `Task.yield()` holds the main thread and a
core. A page load waits for a web content process to launch, and that
launch needs both, taking longer the busier the Mac is.

A page that has finished loading may not be drawn yet, and a scroll made
before it is can be lost. A test that scrolls puts its web view in a window
and waits for a frame or two before and after the scroll, as
`TabHandoffTests` does.

CI's `mobile-ios` job runs the same tests on the Mac runners whenever a
pull request changes what the app is built from: `mobile/`, `engine/`,
and the desktop's files the app takes its icons and art from. A change to
Markdown files alone doesn't run it.

## Docs screenshots

`SvalUITests/DocsShots` stages the website docs' iPhone and iPad
screenshots on the sample Workspaces. It skips unless
`TEST_RUNNER_SVAL_DOCS_SHOTS` names a folder, so other test runs pass over
it. Each screenshot is saved as `docs-iphone-<shot>.png` or
`docs-ipad-<shot>.png`, the name a docs page gives the Screenshot
component. An iPad makes only the shots where its screen differs from an
iPhone's.

Run it on the CI Mac runner with the `ios-shots` workflow. It runs only
on dispatch, so push the branch, then dispatch the workflow on it:

    POST /api/v1/repos/Sval/sval/actions/workflows/ios-shots.yml/dispatches
    {"ref": "<branch>"}

The run builds the app, sets the status bar to 9:41 with full signal and
a full battery, and runs `DocsShots` on an iPhone 17 Pro simulator, then on a
13-inch iPad Pro. The run's page in Forgejo keeps the screenshots for a
week as the artifact `ios-docs-shots`, which holds `ios-docs-shots.tgz`.

To put a screenshot on the site, copy the PNG to `website/screenshots/`,
then run `node scripts/screenshots.mjs` in `website/`. The script makes
the AVIF and WebP sizes and the screenshot's entry in the site's list of
screenshots. Commit all three. The sample
Workspaces' tabs load live sites, so check every screenshot for a banner
or popup first.

## Launch options

Pass these after `--` to `xcrun devicectl device process launch`, or in
the scheme's arguments in Xcode.

- `-svalDemo`: opens the demo, with its stand-in folder and sample
  Workspaces. `-svalDemoFresh` starts it over. `-svalDemoJoin` opens on
  setup's pairing code, and `-svalDemoStart` opens on starting a new sync.
- `-svalOfferDefaultBrowser`: opens on first run's default browser step,
  over the browser as it stands, folder and sync included.
- `-svalPageDiagnostics`: logs each page's media, scripts, and Picture in
  Picture.
- `-svalNoBlocking`: turns off ad and tracker blocking. Use it to tell
  whether the blocking rules break a page or the page is broken anyway.
  `-svalNoPageRules` keeps request blocking on and turns off the page
  rules: the lists' element hiding and scripts.
- `-svalTranslates`: offers to translate every page in another language,
  whether or not the device can. The simulator can't translate, so this
  shows the Translate button there, and a tap on it brings up iOS's notice.
- `-svalPlaybackSession`: sets the audio session to playback at launch.
- `-svalPrivacyCheck`: runs a private session with a random marker in its
  pages and storage, ends it, then searches every file the app can reach
  for the marker. The result goes to the log.
