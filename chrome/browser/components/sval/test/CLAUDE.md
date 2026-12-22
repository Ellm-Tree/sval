# Sval's tests: rules for contributors

Run every test through
`scripts/test.sh`, never `./mach test`. Sval's ESLint plugin
(`chrome/tools/lint/eslint/eslint-plugin-sval`, run by `lint.sh`) enforces
the rules that name one of its rules; its `lib/baseline.mjs` lists
unmigrated files and only shrinks.

## What a test is for

- **Name the behavior a test guards** before changing the test, and ask
  whether Sval should have that behavior. A test that exercises a retry, an
  undo path or the cleanup of a leftover state points at a design bug. Fix
  the design, then delete that retry, undo or cleanup code with its tests
  (`CONTRIBUTING.md`, "Design rules").
- **Assert what the user sees:** the outcome a user would notice in Sval.
  File counts and file names are internal, so a test leaves them alone.
- **Test Sval with its defaults.** Never push a pref or stub a setting to
  make the asserted outcome reachable. Only a test of a pref's own choice
  sets that pref. Be polite is the one exception: `agentSetup` unticks it
  as a user would, since every page comes from the harness's own server
  and each held action costs a second. A test of Be polite's pace passes
  `polite: true`.
- **One test waits out each real timer.** Other tests reach the timer's
  end state another real way, and no test shortens the timer with a pref.
  The agent page deadline is the exception: a test of a page that never
  answers shortens it with `setPageTimeoutForTests`, since each would
  otherwise wait out 30 seconds.
- **Test a setting on both paths:** already on when a window opens, and
  turned on in an open window. Check the console for errors at startup
  with the setting on. Code that runs at window mount can't assume
  `gBrowser` or other globals set up later in the window's startup.
- **A look test asserts a visual bug,** such as a gap, the wrong rounding
  for the platform, or Firefox's padding, font or fill showing through.
  The test checks that the property is set.
- **A look test compares what it measured, never a coordinate.** It
  asserts how two boxes stand to each other: one inside the other, two
  edges meeting, the room on one side matching the room on the other. A
  size the design names comes from its token's computed value, never from
  a number written in the test. A check that needs a number of pixels runs
  on macOS alone.
- **Compare two lengths with head.js's `sameLength(actual, expected,
  what)`,** or `lengthsMatch(a, b)` in a wait
  (`sval/hand-rolled-tolerance`). They allow 2 pixels, because each
  platform and display scale rounds to device pixels in its own way. Two
  edges drawn to meet, such as a popover's stem and its button, are held
  closer by `edgesMeet(a, b)`: one device pixel, so a seam shows as a
  failure. A test never picks a tolerance of its own.
- **Read a look once the surface has come to rest,** on the mark the
  surface sets when it has, such as a popover's `sval-stem="placed"` or a
  page's cleared `data-busy`. Read every length a comparison uses in the
  same turn, with no `await` between them: a box that grows between two
  reads fails the comparison with nothing wrong.
- **Suspect the test as much as the product.** When a test fails or
  flakes, look for wrong waits, assumed state, order dependence, a test
  that passes with the feature broken, duplicates and repeated timer waits.
- **Read a flake's log before its test.** `scripts/test.sh`'s re-run hides the
  first failure behind a green job, but the job's log keeps it. Compare the
  time each task took with a passing run's, and read the end of the task
  before the one that failed. To prove a cause, make the slow step slow on
  purpose and see the same failure. Running a test again and again proves
  nothing when it passes.

## Running

- **One test run at a time across every worktree**, enforced by a lock in the
  shared git directory. Under contention the browser does not go idle in time
  for the harness's `ensureVsyncDisabled`, and runs fail spuriously.
- **To stop a run, signal the script's own PID**; it stops everything the run
  started. Never use `pkill -f`: it also matches other test runs.
  `scripts/test-runner-test.sh`, run by `lint.sh`, checks that a stopped run
  leaves nothing behind. The script warns while a `run.sh` browser is up.
- **Each run has its own temporary directory.** `scripts/test.sh` points
  TMPDIR (TMP and TEMP on Windows, `DIRHELPER_USER_DIR_SUFFIX` on macOS) at a
  fresh directory and removes it when the run ends, however it ends. Tests
  need not remove what they make there; `SvalTestTemp.sys.mjs` gives unique
  paths in it.
- **On macOS the suites run headless.** A headed run raises its window before
  every test (`Tester.nextTest` in `testing/mochitest/browser-test.js`) and
  takes the keyboard; headless Gecko simulates focus
  (`HeadlessWidget::RaiseWindow`). `SvalHeadless.sys.mjs` keeps native menus,
  pickers and notifications off the desktop. `SVAL_TEST_HEADED=1` shows the
  browser; leave the machine alone then, because a background app gets no
  focus and the run stalls.
- **`SVAL_TEST_COVERAGE=<dir>`** leaves the run's JavaScript line coverage in
  `<dir>` as LCOV, one `.info` file per JS runtime, files named by URL or path.
- **A test fails when it stalls, never because it ran long.** The harness
  looks at a browser-chrome file every 45 s, fails one that has logged
  nothing for the last half of that, and lets one that keeps logging run on
  (`mochitest-long-test-not-failed.patch`). It ends any file at 495 s, or
  45 s later for each step of `requestLongerTimeout`. How long a file takes
  is no reason to split it: splitting saves no time. The daily run files
  "got slower" for a file that takes over 1.5 times what it used to on one
  platform, three runs running. Find the change that slowed it, or close
  the issue if the new time is the file's own.
  An xpcshell file has 30 s in all, however much it logs, and shares the
  machine with other files. One that runs the engine through many tasks sets
  `requesttimeoutfactor = 2` in `xpcshell.toml` once its log shows it was
  still moving from task to task as the time ran out.
  When a file must be split, name each file for what its tasks cover, never
  `_2` (`sval/numbered-name`).

## Waiting and teardown

- **Await every teardown through `head.js`'s helper**
  `stopFixture({ observer, engine })`. Never
  drop `detach()`'s promise or call an engine's `terminate()`
  (`sval/unawaited-detach`, `sval/bare-terminate`).
- **Bound every event wait with `within(promise, ms, what)`**
  (`SvalTestWait.sys.mjs`; head.js binds it for browser tests, an xpcshell
  file imports it). Wait for the thing itself, never for time
  (`sval/unbounded-wait`, `sval/timer-wait`, `sval/frame-wait`,
  `sval/tick-loop`).
- **A wait that runs out reports its window.** In a browser test, the
  failure of a `within` or a `waitForCondition` ends with the state head.js
  read at that moment: whether the window was active, the focused and
  hovered elements, the popups open, the window's place and size, the
  display scale and the count of windows. Read it before anything else. A
  wait whose cause that state can't show adds its own through
  `explained(promise, describe)`.
- **A hang guard stands alone.** Bound each step with its own `within`,
  sized to that step plus a small margin. An outer `waitForCondition` whose
  async condition can hang guards nothing, since the guard relies on the
  step it guards.
- **A cleanup bounds its waits too.** The harness runs a file's
  `registerCleanupFunction` functions after its time limit has stopped
  (`test_finish` in `testing/mochitest/browser-test.js`), so a cleanup that
  never ends is caught only by the run's no-output timeout, minutes later,
  with nothing named (`sval/cleanup-wait`). Undo state through a chrome API
  where one exists, as `ServiceWorkerCleanUp` removes a site's service
  workers, rather than through a page of the site.
- **Wait for the step after an asynchronous one through head.js.** Gecko
  finishes some steps on a later turn, and a check made straight after reads
  the state before. Select a tab with `selectTab(tab)`, and wait for a switch
  something else started with `switchDone(win)` (`sval/tab-switch`). Read a
  node's accessible with `accessibleOf(node)` (`sval/accessible-read`). Read
  an element Fluent translates after `translated(el)`.
- **Start listening before the act.** A wait set up after the step that fires
  its event, or after an `await` that follows the step, misses an event that
  came first, and then runs out. Make the promise, act, then await it.
- **Wait for a second write as its own step.** One success can set off another
  write that it doesn't wait for: a download finishes before Places has its
  visit. Read the second one in a `waitForCondition`, never once.
- **Take a "before" measurement at rest.** A tile still widening gives a
  `before` that the change under test never crosses. `untilClickable(el)`
  ends once the element and everything around it stands still.
- **Name the event you want, never the first one.** Focus, selection and
  layout each send events of their own, so the first event after an act may
  be about the step before. Match on what the act alone produces.
- **A state that says "closed" can come before the close.** The sidebar and
  Markup answer closed as their slide out starts, and a page of theirs may
  still be loading. Await the promise the close returns before the next task
  opens something there. If a person could be that quick, the failure is
  Sval's: test it in a task of its own.
- **A menu closes when a window takes the focus.** When an act opens a window,
  wait for `SimpleTest.promiseFocus(win)` on it before opening a menu.
- **A poll must not disturb what it waits for.** Each step of a poll that
  runs Sval's own pass can start the clock again, so the wait never ends.
- **Wait for the page itself.** A browser has a load's address from its
  commit, before the new document has a body or has run its deferred
  scripts. A test that reads a page waits with `pageReady(browser, url)`, or
  opens it with `openPage(url)`; one that needs the address alone says so
  with `committed(browser, url)` (`sval/address-wait`). A request that takes
  a page away waits for nothing in that page: its actors go with it, and an
  answer may never come.
- **Act on a control only once a user could.** When the UI hides or
  disables a button until its handler has what it needs, wait for the
  button to show and be enabled before the test clicks it. A click before
  then runs the handler at a moment no user can, and the test fails for a
  reason no user meets.
- **Click with head.js's `clickOn(el, what, options)`** (`sval/bare-click`).
  It waits until the control is drawn, enabled, standing still and the
  first thing under its own centre, or in an open popup, then clicks. A
  control that never gets there fails the click itself, naming what stood
  in the way. `EventUtils.synthesizeMouseAtCenter` sends its event wherever
  the element's centre is, ready or not, and stays for the parts of a
  gesture a test builds itself: a move, a press held down.
- **Press a key with head.js's `keyOn(target, key, what, options)`**
  (`sval/bare-key`). It waits until the window is the active one and the
  focus is on `target` or inside it, then sends the key. A key that can't
  get there fails at the key, naming where the focus was. An open menu or
  panel as `target` need only be open, and a window as `target`, for a
  shortcut, need only be active. The test puts the focus there as a person
  would first; `keyOn` moves no focus itself.
- **Click inside a window that is on the screen.** Send a native mouse event
  with head.js's `nativeMouse(options)`, which fails on a point off the
  screen or past the window, after `moveWindowOnScreen(win)`
  (`sval/native-input`). Each platform treats a point the window does not
  cover in its own way: Windows moves one off the screen to the screen's
  edge (`SetCursorPos`), and Windows and GTK pass a press in a popup's shadow
  margin to the window below, where macOS gives the popup its whole rect.
  Assert what the user sees happen rather than which element took the press.
  An agent's window opens behind the user's, and where Windows finds a
  window covered its pages tick on a throttled refresh driver
  (`InactiveRefreshDriverTimer`), so a wait on such a page waits for the
  event itself.

## State

- **A test makes the state it needs; it never assumes it.** Every
  browser-chrome file starts from Known Good state, which the browser tests'
  `head.js` makes before the file's own setup: one window with one tab, the
  profile's startup prefs, `SvalPanel` with its own methods on the profile's
  engine, that engine holding the profile's startup document, one tab
  observer (`SvalTestSlate.sys.mjs` keeps the recording), and the pointer
  outside every window, so nothing is `:hover`. A task that reads a look
  `:hover` changes locks it (`InspectorUtils.addPseudoClassLock`) or moves
  the pointer itself, and never assumes where the pointer is. The engine's
  files in the profile are put back with its document, and the manifests turn off
  the passes Sval runs on its own (`browser.sval.sync.background.enabled`), so
  the document moves only when a test acts; a task about those passes turns
  the pref on itself. Anything more a file or task relies on, it makes itself
  in its own setup, and it never depends on another file having run or
  cleaned up. The same reset runs again when each file ends, and every
  task's tabs and windows are closed when it ends. After every file,
  Mozilla's included, the harness removes the workspaces it left that no
  window shows (`SvalTestLeftovers.sys.mjs`), since a new window would open
  their tabs, and fails the file if it cannot.
- **A test leaves nothing it did not ask for.** A task fails for each tab or
  window left open that it neither opened through `BrowserTestUtils` nor
  declared with `expectOpened` as what the product opened for it to assert
  on. A file fails, through Mozilla's own end-of-file checks, for a window or
  tab its cleanups left, and for a pref still changed once `pushPrefEnv` is
  undone (`scripts/test.sh` passes `--compare-preferences` to a run of Sval's
  own files; Mozilla's suites run without it, as in Mozilla's CI). Set prefs
  with `SpecialPowers.pushPrefEnv`, or put them back in a cleanup.
- **Assert the state the UI is in, never its wording** (`sval/ui-wording`).
  Wording changes with every copy pass. Assert which element or message
  shows, a state or `data-` attribute, hidden or disabled, a Fluent id. When
  a test needs to tell two messages apart and nothing marks them, add a hook
  in the source, such as a `data-` attribute naming the state. Text the user
  typed or Sval fills in, such as a Workspace's name, a count or a key
  spelled for the platform, is data, and a test may check it.
