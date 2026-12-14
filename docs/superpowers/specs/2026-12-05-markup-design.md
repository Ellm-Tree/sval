# Markup: mark up a page, keep it, share it

**Status:** Proposed.
**Date:** 2026-12-05
**Author:** John Postlethwait
**Builds on:** `2026-10-22-element-picker-design.md` (the mode, its overlay
and pointing), `2026-10-06-agent-control-design.md` §5.2 (agent
permissions), the header-signals spec (pinned site controls), and the
History panel's menus.

Markup lets a person pin notes to a page: to text, to any element, or to
the page as a whole. A note is a to-do or a comment, and one with no text
is a highlight. Notes are made in a mode, Markup, and belong to the page's
address: they sync to every device, follow a tab into an Agent Workspace,
and travel to another person as a link. Each note is stored as one W3C Web
Annotation, and this spec says "annotation" only for that record.

## Rules

- **The stored format is the W3C Web Annotation Data Model.** Any tool that
  reads it can read Sval's notes, and an agent reads them as plain JSON.
  Sval's own fields live under Sval's namespace in the JSON-LD context, so
  other readers skip them. The W3C Protocol is not used: storage and
  transport are Sval's.
- **Making notes is a mode.** The page goes inert while it is on, so a link
  or a button can be marked up without being followed or pressed.
- **Notes belong to the page's address,** never to a tab. They show
  wherever the page opens, on every device, and follow a tab into any
  Workspace with no step of their own.
- **No freehand ink.** Ink is a set of screen coordinates, which break when
  the page reflows or opens on another screen size. Notes anchor to text
  and elements, and a note's card points at its anchor.
- **Notes from a link never save themselves.** Any page can link to another
  page with notes in its address, so opening a link only shows them. Keep
  saves them.
- **An agent never reads notes someone else wrote unless the user kept
  them,** and then labelled as written by someone else.
- **Off in private windows.** Notes sync, so a private window cannot make
  or keep them. Shared notes from a link show there, without Keep.
- **Only pages with a site.** `about:`, `file:` and Sval's own pages have no
  site controls and take no notes. An address `SvalSyncableAddress` refuses
  takes none either.
- **No default shortcut key,** as with Snip and Remove from this site.

## How others do it

- **Arc's Easels** are a canvas of screenshots, live clips of pages, text
  and drawing, kept apart from the pages themselves.
- **Hypothesis** anchors notes to passages with W3C text quote selectors
  (the exact text and a little before and after it), and shares them through
  its own server.
- **Glasp, Liner and Diigo** are extensions that highlight and sync through
  their own accounts.
- **Chrome** tested page notes in its side panel in 2022 and 2023, behind
  flags, and never shipped them. Edge's old engine drew ink on a screenshot
  of the page. Vivaldi's Notes save selected text and its address to a
  sidebar.
- **AI browsers** (Comet, Gemini in Chrome) highlight text to ask about it,
  and keep nothing.
- **Agent tools** (the Highlight extension, Markagent) let an agent add
  highlights, or turn a person's notes into a prompt.

No browser has notes of its own that anchor to the page, sync and reach an
agent.

## 1. The record

Each note is one W3C annotation:

- `target.source` is the page's address. Its fragment is dropped when the
  fragment names an element of the page, as an in-page jump such as
  `#section-2` does, and kept when it names none, as an app's route such as
  `#/inbox/42` does. The test is the one a browser makes to scroll to a
  fragment, and Sval makes it when a note is made and on every visit,
  so each view of an app that routes on the fragment is a page of its own
  and an article's sections are one page.
- `target.selector` is a `TextQuoteSelector` (exact, prefix, suffix) for
  text, or a `CssSelector` for an element. A page note has no selector.
- `motivation` is `highlighting` for a highlight with no text,
  `commenting` for a note with text.
- `body` is a `TextualBody` in plain text.
- `motivation` is `replying` for a reply, whose target is the note it
  answers.
- `creator` is the author: `{ id: "urn:uuid:…", type: "Person", nickname }`.
  The id is made once per person and syncs with the Sval Card, so every
  device of one person is one author. The nickname is the Card's title. A
  device id is never an author: it would split one person into several and
  put an identifier for their hardware in every link.
- `created` and `modified` are set as the spec defines them.

Sval's namespace (`sval:`), whose JSON-LD context is
`https://ns.sval.app/markup.jsonld` (`website/ns/`, a Cloudflare Pages
project of its own, `sval-ns`, kept apart from the website so no change to
the site can move it), holds:

- `sval:status`: `open` on a to-do. A note without it is a comment (§3.3).
- `sval:offset`: where the note's card sits, as x and y from its anchor's
  box. An offset from the anchor survives a page that reflows or opens on a
  narrower screen. When it would put the card outside the page, the card is
  drawn at the nearest edge.
- `sval:shared`: present on a note kept from a link, so it stays
  marked as someone else's.
- `sval:seed`: on `creator`, the Card's seed, from which its art is drawn.
  Nothing else of the Card goes in a note.
- `sval:app`: on an agent's `creator`, the app it runs in, whose mark its
  notes show (§6.2).
- `Agent`: a `creator.type` beside the W3C model's `Software`, for an AI
  agent (§6.2).

### 1.1 Storage

Notes are a fourth engine document, `markup`, on the same pass and key as
workspaces, settings and favorites (`docs/host-contract.md`, "Markup").

- **A page is a root node** whose `url` is the page's address. Its id is a
  UUIDv5 of the address, so two devices that each add a page's first
  note write one page.
- **A note is a child of its page, and a reply a child of its note.**
  Deleting a note deletes its replies, in one write, and a page's last
  note takes its page node with it.
- **The record is the content group, and the card's offset the placement
  group.** An edit to a note's text on one device and a drag of its card on
  another both survive the merge, as a rename and a move of a tab do. A
  to-do's state lives in its status replies, so no group holds a state.
- **Adding a note touches every node above it.** A peer that deleted its
  page or the note it answers, unseen, keeps them, so a reply never
  arrives without its thread. A note whose parent is gone anyway is left
  where it is, on no page, since its page can't be told from it alone; the
  tree's repair never files one in a workspace.
- **The engine checks only the frame:** a record is a JSON object of at most
  32 KiB, and a page address 1 to 8 KiB. The record's contents are the
  host's.
- Deleting a note leaves nothing behind, by the engine's rule for every
  node: it is gone from every copy.

Nothing about a note reaches `sval-log.txt`, a crash report or
feedback (CONTRIBUTING rule 10). Ids and counts are enough.

## 2. Entry points

Every entry point enters the mode on a page, and leaves it when the mode is
on.

- **Site controls:** a Markup button, pinned by default with JavaScript and
  Snip.
- **Launcher:** "Create Markup" enters the mode and "Exit Markup" leaves it.
- **A tab's menu** in the Workspace panel: Create Markup, or Exit Markup on
  a tab in the mode. On a tab that is not selected, it selects the tab
  first.
- **The Tab menu** in the menu bar: the same item, on Markup's key.
- **The page's context menu:** the same item, beside Take Screenshot, on a
  page that takes notes and not over a field.
- **The History panel's row menu:** Create Markup opens the page in a new
  tab in the window's Workspace and enters the mode once it has loaded.
- **The Markup tab** (§4): its count.
- **A key** with none assigned, "Create or exit Markup" in Settings ›
  Keyboard shortcuts.

A private window offers none of them, since notes sync.

Esc, Done in the sidebar or the same button again leaves the mode. Notes
save as they are made, so leaving asks nothing.

### 2.1 Icons

All are Lucide's, each in a circle where it is a button.

- **Markup** (the button, the Launcher commands, the menu items, the
  sidebar's switcher and the Markup tab): `highlighter`.
- **Markers** in the page's margin: `message-square-text`, a note's shape.
- **The sidebar's tools:** Text `text-cursor`, Element `mouse-pointer-2`,
  Page `file-text`.
- **Open All:** `message-square` while notes are closed, `message-square-text`
  while they are open: the icon says the state, as the eye's does.
- **A card's kinds:** To-do `list-todo`, Comment `message-square-text`. A
  to-do's own box: `square` open, `square-check` done.
- **Delete:** `trash-2`. **Close:** `x`. **Send a reply:** `arrow-up`.
- **A page note's marker:** `file-text`.
- **Share Markup Notes:** `share`. **Show and hide:** `eye`, `eye-off`.
- **An agent's note:** its app's icon (`SvalAgentBrands`).
- **Markers** are tabs that grow out of the page area's edge, in the
  chrome's colour with the frame's line and a strong shadow. The glyph says
  what the note is (a to-do `list-todo`, a done one `square-check`, a
  comment `message-square-text`, a highlight `highlighter`, a page note
  `file-text`), in the chrome's ink on every note, and a shared note's tab
  has a dashed pink edge; a note's card names who wrote it.
  Tabs that would overlap stack down, each under the one before.
  The pointer on a tab shows Sval's own tip beside it, in the card's
  colours: what the note says, "By you" or "By" and its author's name, and
  when it was made, as a full date and time.
- **Markup's colour is pink** (`#ff2d87`), its own, on highlights,
  outlines, the Element tool's outline and a card's line to its anchor. A
  text note is outlined as an element note is, thinner.
  Every line drawn over the page is pink with a dark edge beside it, so one
  of the two stands out on any page, a pink one included. Remove from this
  site picks in red with a dashed line, and Snip in orange with a solid
  one, so no tool's outline reads as another's.

## 3. The mode

The mode is an actor of its own (`SvalMarkupChild`), built as the element
picker's overlay is: anonymous content, with every pointer and key event
taken at the window root while the mode is on. The picker picks one element
and ends, where this mode selects text, draws cards and keeps a sidebar, so
the two share the approach and none of the state. Entering either leaves
the other. While the mode is on, the page gets no input: clicks follow no
link and press no button. Scrolling works.

### 3.1 The sidebar

The Markup sidebar is the window's one sidebar, as History's and an
extension's are (`SvalSidebar`), so it opens on the side opposite the
Workspace panel, narrows the page instead of covering it, and slides as
History does. The sidebar's top row stays hidden over Markup, whose own head
leaves the mode. Closing it leaves the mode.

- **Its head** is the Markup icon and "Markup Notes", with Share Markup
  Notes and Save Markup Notes as a File (§7.1), and Done, which leaves the
  mode. Its buttons and its choice of tool are Sval's own
  elements (`sval-button`, `sval-choice`), so they look and behave as every
  other Sval button does.
- **Tools:** Text, Element and Page, one choice in segments, the
  chosen one filled. Text is chosen on entering. In a sidebar too narrow
  for their words, the tools show their icons alone, named still for
  assistive tech and by their tooltips.
  - **Text:** drag across text, double-click a word or triple-click a
    paragraph. A card opens for the selection.
  - **Element:** the element picker's outline shows what the pointer is
    over, and a click opens a card for it. The card names the element and
    its selector, and has Remove from this site's own slider
    (`SvalDepthSlider`), which widens the note to the element's parents.
    With no parent to widen to, the slider does not show. The card stays
    placed by the element first clicked while the slider moves, and its
    tail follows the element chosen, so the slider never moves out from
    under the pointer.
  - **Page:** choosing it opens a card for the page as a whole, and
    while it is chosen a click on the page opens another, or closes the
    card open.
- **Show Markup and Open All Markup Notes,** two labelled switches under
  the tools, each after the icon its Markup tab button shows for its
  state, set the prefs the tab's eye and Open All set (§4), so a switch
  and its button always agree. Open All is disabled
  while notes are hidden, as the tab's is.
- **The list** is in sections, each under a header that folds it away:
  To-dos, the open ones; Comments; Highlights; and last Completed To-dos,
  folded at first, whose header has a switch that shows done to-dos on the
  page, off at first. A section with nothing in it does not show. A note
  keeps its kind's section wherever its anchor is: whether the page shows
  the anchor is a state, not a kind. Within a section, notes run in page
  order, page notes first, then those whose anchor the page lost or hides
  now, oldest first, having no place on the page to sort by. A row says
  what the note says and when it was made; a to-do's row has its box; a
  row whose anchor the page doesn't show has a mark beside its time,
  Lucide's `link-2-off` named "Not found on this page", or `eye-off` named
  "Hidden on the page now". Choosing a row scrolls
  to its note and opens its card. Each row has a delete button.
- **Clear Markup Notes,** a quiet button in the list's footer, asks first, in Sval's danger dialog,
  then deletes every note on the page and their replies in one write.
- **Shared notes** from a link sit above the list with Keep (§7).

A choice in the sidebar hands the keyboard to the page, so Esc and typing
reach the card. Esc in the sidebar does what it does on the page.

**The sidebar is the mode.** While the Markup sidebar shows in a window,
the window's selected tab is in the mode, however the sidebar came to show:
an entry point, or the window opening with the sidebar it last showed. No
other state says whether the mode is on. Closing the sidebar, or switching
it to another, leaves the mode; selecting another tab moves the mode to it;
a selected page that takes no notes closes the sidebar. The mode follows
which sidebar shows (`SvalSidebar.currentID`, told by
`SvalSidebarChanged`), so the sidebar's page loading again changes
nothing. The tool is the window's, and starts at Text each time the
sidebar shows.

### 3.2 Cards

One card is open at a time. Opening another, or clicking the page away
from it, closes it.

- **A card takes the Workspace's colours:** its colour and ink, the address
  bar's fill for its fields, and the accent for what is chosen.
- **Its head** holds To-do or Comment, a pill holding two with To-do chosen
  for a new note, a delete button and a close button. Someone else's note
  shows its author's name instead of the choice.
- **Its field** opens focused on a new note. Enter saves, and Shift+Enter
  starts a new line. Under the field, the time the note was made, and Save,
  a pill that saves as Enter does and is enabled once there is something to
  save: a new note, or a change to the text or the kind.
- **Its thread** lists the replies, each with its author ("You" for the
  user's own), its time and a delete button. A status reply reads "Marked done" or
  "Reopened" when it says nothing.
- **Reply** is a field of its own at the foot, set apart by a line, with
  Send, a circle with an arrow that is enabled once there is a reply.
  Enter sends too. A note takes replies once it has text.
- **Esc** closes the card and lets go of a note not yet saved. With no card
  open, Esc leaves the mode.
- **Placement:** beside its anchor, never over it: to the right, else the
  left, else below, else above, inside the page area.
- **What ties a card to its anchor** is a tail on the card's edge: a 6px
  point in the card's own fill and line, kept clear of its rounded corners,
  as popovers point at their buttons (Floating UI's `FloatingArrow`). It
  goes on a side some of the anchor lies past, where the two share a span
  along that side, nearest first and a left or right side on a tie, so a
  card laid over a wide anchor points sideways into it. With no such side,
  it goes on the side facing the anchor. Up to 48px from the anchor the
  tail alone ties them. Farther, a curve in the accent runs on from the
  tail's tip to a dot on the anchor, over a halo in the card's colour so it
  reads on any page, so the line always starts from the card's own shape.
  Neither shows while the card covers its anchor whole. The open note's
  anchor is outlined in the accent too.
- **Cards drag** by their head anywhere on the page. The anchor stays, the
  tail or curve follows, and the offset saves (`sval:offset`).
- **A note saved with no text is a highlight.**

### 3.3 To-dos

- **To-do or Comment** is the card's first choice. A to-do carries
  `sval:status: open`; a comment carries none. Choosing Comment on a saved
  to-do takes its box away at once, and Save writes it as a comment.
- **Done is a reply.** Marking a to-do done adds a reply carrying
  `sval:status: done`, with a message or none. Reopening is a reply carrying
  `open`. A to-do's state is its latest status reply's, so nobody edits the
  to-do's text, and its thread keeps the history.
- **An open to-do shows an empty box; a done one a ticked box,** on its
  card and in its sidebar row. Either marks it done or reopens it.
- **A to-do done fades off the page** and moves to Completed To-dos. Done
  to-dos show on the page again only with that section's switch on, this
  device's choice. A to-do someone else checked off, as an agent does,
  stays on the page, drawn done, until the user opens its card from its
  marker, its bubble or its sidebar row, and fades then: the user sees
  each result before it goes. Which to-dos wait is this device's and this
  run's, and an agent's own showing of its change opens no review.
- **A note moves with a reply.** A reply carrying `sval:anchor` pins its
  note to new text or a new element, as when the change a to-do asked for
  replaced the text the note was on. The latest such reply decides where
  the note is, as the latest status decides its state, so nobody edits
  another's record and the thread keeps where the note was.
- Two states. A third needs a reason nobody has given.

### 3.4 Selecting text

The overlay takes the pointer, so the page's own text selection never runs.
With the Text tool, the pointer over the page is the text cursor, from a
layer of the overlay under everything else it draws.
Sval builds the range from the drag (`document.caretPositionFromPoint`) and
draws it. Double-click selects a word and triple-click a paragraph, as the
page's own selection would.

## 4. Outside the mode

- **The Markup tab** grows out of the page frame's bottom-right corner,
  in the link preview's treatment (`#statuspanel` in `sval-header.css`): the
  chrome's colour, the frame's line, the concave fillets, and the cutout in a
  see-through window. It shows on a page with notes.
- It holds four controls: the count, "3 Markup Notes", a pill that enters
  the mode; Open All, a circle button that shows every note with text open
  at once, each as a bubble by its anchor saying who wrote it, when and the
  start of what it says, with the card's tail, and opens its card when
  chosen; an eye, a circle button that shows or hides notes, in the mode
  and out of it; and Share Markup Notes, a circle button (§7). While notes are
  hidden, the open card's note still shows, and Open All waits. Open All is
  this device's choice; the eye's syncs.
- **While the sidebar slides in or out,** the page's corner moves, so the
  tab drops out of sight and rises again when the slide ends.
- **Hiding is one synced choice for every page.** While notes are hidden,
  the tab stays, so a page still says it has some.
- **The link preview moves to the bottom-right corner** while the pointer is
  over it (`[mirror]`). Then the Markup tab drops out of sight, and it
  rises again when the preview leaves.
- **A see-through window shows itself through the tab,** as through the
  link preview's: the page is cut in the tab's shape, beside the link
  preview's cut, in the corner opposite it (`sval-header.css`, status
  panel).
- Cards fold away so they cover nothing. Highlights stay drawn, and a
  marker for each note shows where notes are. A page note's marker, with
  the page glyph, stacks at the top of the markers' edge, and its card
  points at it. Clicking a marker opens its
  card to read or edit it, and Esc closes it.
- **A marker is a tab with a note glyph** (§2.1), level with its note's
  anchor, on the edge of the page area away from the scrollbar: the left of
  a left-to-right page, the right of a right-to-left one. The scrollbar and
  the markers never share an edge.

## 4.1 In Settings

A site's page in Settings › Sites has a Markup Notes card: each page of the
site with notes, how many it has, and Open, which opens the page in a new
tab; then, in the card's footer, Clear Markup Notes, which asks first, in the danger dialog,
and deletes every note on every page of the site in one write. A site with
none says so. The store lists the pages from the engine's `markupPages`
view, filtered by `siteOf`.

## 5. Drawing and anchoring

- **The page can't see notes.** Highlights, cards, curves and markers all
  draw in anonymous content (`Document.insertAnonymousContent`), as the
  element picker's overlay does. Highlights are the text's rectangles
  (`Range.getClientRects`), redrawn as the page scrolls, resizes and
  changes, as the find bar's Highlight All draws them (`FinderHighlighter`).
  The CSS Custom Highlight API is not used, because a page reads its
  registry (`CSS.highlights`), and a selection type of Sval's own would be a
  Gecko patch for what anonymous content already does.
- **A text anchor is a W3C text quote with its position**
  (`SvalMarkupAnchors`): the exact text, up to 32 characters on each side,
  and where it starts in the page's readable text. Finding it again takes
  the occurrence whose context matches most, then the one nearest the
  position. A share link's `text=` directives come from Gecko's
  `createTextDirectiveForRanges`, as Copy Link to Highlight does (§7.1).
- **Element anchors** are a path of `tag:nth-of-type` steps from the
  nearest ancestor with an id no other element has, or from `body`
  (`SvalMarkupAnchors`), and must match one element. Remove from this
  site's selectors name every element with the same class or attribute,
  which a page adds more of as it lazy-loads images and fills menus, so
  they lose a note's element as the page fills in.
- **An element's outline** is a thick accent line with a soft halo. It is
  drawn above the page, so it is left out while a positioned layer of the
  page, as an open menu is, lies over the element; a float beside it, as an
  infobox is, lies over its box but not its content, and leaves it drawn, and Markup draws again after
  a click, a change, or a class, `hidden`, `open` or `aria-expanded` that
  changes.
- **A detached note shows with the page notes.** A note whose anchor the
  page no longer has, or whose anchor takes no space now (`display: none`,
  a closed `details`, a collapsed menu), has its marker in the page notes'
  stack, after them, and its card and bubble point at that marker, so every
  note shows somewhere and Open All is never empty. Its card says why: "Not
  found on this page", or what it is pinned to and that it is hidden now.
  It draws no highlight or outline, having nothing to draw around, and goes
  back beside its anchor once the anchor shows again. A note lost for good
  keeps its kind's section in the list, marked (§3.1).
- Notes inside frames and in PDFs are out of scope (§11).

## 6. Agents

Agents work through sval-mcp's tools, never the mode or the sidebar. Every
tool works on a tab in the agent's own Workspace, so an agent never looks up
notes by address and sees only pages the user gave it.

### 6.1 Reading

- **`get_markup_notes(tab)`** returns the page's notes as W3C JSON.
  Each carries the text it anchors to, the `ref` of its element in the latest
  snapshot, `found: false` when the page no longer has its anchor, its
  author (the user, someone else with their Card's title, or a named agent)
  and a to-do's state. Its result has a `format` block naming the W3C Data
  Model's address and Sval's reference page.
- **`get_snapshot` starts with one line** when the page has notes,
  naming their count and `get_markup_notes`, so an agent knows to ask.
- **Markup Notes are a permission per site,** asked as a site's console is
  (`SvalAgentPermissions`): the alert the first time, "Remember for", and the
  rule in Settings › Agents. One answer covers reading the site's notes,
  adding notes and replies, and removing the agent's own. Sval asks at the
  agent's first Markup call on the site, a read of a page with no notes
  included, so the question comes at the start of the agent's Markup work.
- **Someone else's notes reach an agent only once the user kept
  them,** labelled by `creator` and given as page content. A stranger's note
  is a way to put instructions in front of an agent.

### 6.2 Writing

- **`add_markup_note(tab, quote | ref, note?, todo?)`:** pins to a text quote or a
  snapshot `ref`. The agent is the author: `creator` is
  `{ id, type: ["Software", "Agent"], nickname: <the agent's name>,
  "sval:app": <its app> }`, and its notes show the app's mark beside its
  name (`SvalAgentBrands`). `Software` is the W3C model's class for an
  application, which every reader of the model knows; `Agent` is Sval's.
  The id is drawn from the agent's pairing by a one-way hash, so its notes
  stay its own across sessions and no record carries the pairing's id.
- **`reply_to_markup_note(tab, note_id, note?, todo?, quote | ref?)`**
  answers a note in its thread, with `todo` marks a to-do done or reopens
  it, and with `quote` or `ref` moves the note to what replaced its text or
  element (§3.3). An agent
  may change the state of anyone's to-do: the author rule covers text, and a
  state is a reply.
- **`remove_markup_note(tab, note_id)`** removes a note with its replies, or one
  reply. An agent never edits the user's or anyone else's text.
- **An agent's notes save at once,** with no Keep: a paired agent is
  an app the user approved, where a link can come from anyone. They stay
  marked as the agent's, each with its X.
- **The user sees each change as it lands.** A note an agent adds, answers
  or removes puts its tab in Markup mode, scrolled to the note with its card
  open until the agent's next call in the tab, which closes the card. A note
  is pinned to text or an element, so the sidebar's reflow moves none.
- **The agent hands its work back.** `get_markup_notes`' and
  `reply_to_markup_note`'s descriptions tell the agent to call
  `hand_to_user` once it has worked through the user's notes, saying what to
  review: the user is not watching each reply land, and the hand-back is
  what tells them the work is ready.
- **Removing a note the agent didn't add is a second permission,** per
  agent: asked the first time, and set in Settings › Agents on the agent's
  page as "Remove notes the agent didn't add". Adding a note never touches
  the site, so Be polite never holds it back.
- **No share tool.** A link takes the user's notes out of Sval, which is the
  user's call.

### 6.3 Moving a tab to an agent

Notes belong to the page, so a tab moved to an agent's Workspace keeps
them. Move to Workspace's dialog, which says whether the agent gets the
user's sign-ins, adds one checkbox when the page has notes: "Let
<agent> read and add Markup Notes on this page's site", ticked. Ticked, it
sets the Markup Notes permission for the page's site, so the agent is not
asked again.

### 6.4 The format, for agents

- **The essentials are inline** in `get_markup_notes`'s and `add_markup_note`'s
  descriptions: the records are the W3C Web Annotation Data Model, and Sval
  adds `sval:status` for a to-do, status changes as replies, the author rule,
  `sval:offset`, `sval:shared` and the `creator` shape. No model has learnt
  these anywhere else.
- **`get_markup_note_format`** returns Sval's reference: the parts of the Data
  Model Sval uses (selectors, bodies, motivations, `creator`, replies),
  every addition with an example, and the W3C spec's address. Sval serves it
  itself, so it works offline. Its description gives its size, counted at
  build time and written as "about N tokens", and says it is optional for a
  model that knows the Data Model, since the inline descriptions cover
  Sval's additions. The full W3C document, about 284 KB of HTML, is too
  large to hand a model and is mostly what Sval does not use.
- **Every record's `@context`** names a Sval context file that defines each
  `sval:` term, and Sval's docs have a reference page for people and for
  agents that browse. The tool, the page and the context come from one
  source, so they never differ. The page merges with the feature, held to
  its release (`docs/writing-style.md`).

## 7. Sharing by link

### 7.1 The link

Share Markup Notes, a button in the sidebar and in the Markup tab
(§4), copies the page's address with the notes in its fragment
directive:

    https://example.com/article#:~:text=rates%20fell,in%202024&sval=<data>

- **The `text=` directives are for the page,** one per text note, in page
  order, as Gecko writes them for Copy Link to Highlight
  (`createTextDirectiveForRanges`). A browser without Sval highlights
  them. A share always carries at least one: one made only of element pins
  and page notes adds one for the words before its first pin, or the
  page's first words, so §7.2's gate has a directive to read.
- **`sval=` carries every note whole,** quotes included, deflated and
  base64url-encoded (`SvalMarkupShare`). Gecko drops a directive it can't
  find, which would shift a match by position, so a note finds its own
  text, as a saved note does.
- **A page that uses `#` keeps it.** The directive follows the existing
  fragment (`#/inbox/42:~:…`), and browsers strip everything from `:~:` on
  before the page sees it. A page with no fragment gets `#:~:…`.
- **The site never sees the notes.** A fragment is never sent to the
  server, and Gecko removes the fragment directive from the address page
  scripts read.
- **Over 4,000 characters,** or with no text on the page to point at,
  Share makes a `.sval` file instead: a W3C `AnnotationCollection`, each
  note and reply one annotation. Sval is the file's app on macOS, Windows
  and Linux (`markup-file-type.patch`, the Linux packages' MIME type), whose
  type is `text/vnd.sval.markup+json`: Gecko shows a `text/` type it
  doesn't know as plain text, and offers an unknown `application/` type as
  a download. A `.sval` file opened in a tab opens its page in the file's
  place, with the file's notes shown as a link's are.
  The user chose the file, so it needs no text directive, and its notes
  pass the same checks. Save Markup Notes as a File, in the sidebar's head,
  saves this file for any page with notes of its own, whatever a link
  could carry, and is disabled where Share is. Either save names the file
  for the page's title and " - Markup Notes", and its type is Sval Markup
  Notes. The figure comes from
  §12's measurements and the 4,096-character limit of Telegram and of the
  WhatsApp Business API, and is to be confirmed by testing each app (§10).
- **A page with over 500 notes, or over 2,000 replies,** shares nothing:
  §7.2's checks refuse that many, in a link or a file. Share and Save
  Markup Notes as a File then write nothing and say so in the hint that
  confirms Share's copy: "This page has too many notes or replies to
  share", with the two limits under it.

### 7.2 Opening a link

- **Gecko's gate decides.** Sval applies `sval=` exactly when Gecko applied
  the link's text directives, which `FragmentDirective.getTextDirectiveRanges`
  answers. Gecko allows a load from the browser's own interface or one that
  follows a user action (`Document::ConsumeTextDirectiveUserActivation`). A
  page the user has just opened can still navigate once by script with its
  directives applied, so a site can land a person on shared notes no
  one sent them. What keeps that harmless is the rest of this section:
  shared notes are marked as shared, show their author as a claim,
  and never save without Keep.
- **Sval reads `sval=` in the parent.** The page's document drops the whole
  fragment directive (`Document::SetDocumentURI`), and the browser's
  `currentURI` and the session history entry keep it, so Sval reads it
  there and needs no patch for it.
- Sval decodes the notes, draws them, enters the mode and opens the
  sidebar on them. Gecko has already scrolled to the first `text=` match,
  and Sval then takes Gecko's own highlights of the link's text away
  (`removeAllTextDirectives`), since its notes show the same words.
- **Shared notes look different from the user's own:** their marker
  is filled with a dashed white ring, their card has a dashed edge, and
  each names its author with a person's icon before the Card title the
  link claims, "Shared by" in the sidebar. A link proves nothing about who
  made it, so the author is what the link claims, and anyone can copy a
  Card's title. A shared note shows no app's mark.
- **A note from a link is never the user's own,** whatever author it
  names, kept or not: every link the user shares names their author id.
- **Keep,** above the shared notes in the sidebar under Shared notes,
  keeps all of them, in one write.
  Each has its X, so the user removes the ones they don't want first.
  Shared notes not kept go when the page does.
- **A note's text changes only on its author's side.** The user can
  drag, remove or reply to someone else's note, and can't edit it. A
  reply is the user's own note, drawn as a thread on the card and in
  the list.
- **Merging is by id.** Kept notes join the user's own on the page,
  and ids never collide. A note of the user's own that comes back in
  a link keeps the user's version, and replies to it attach. A newer
  version (`modified`) of someone else's note replaces the older.
- **Kept notes stay someone else's** (`sval:shared`, `creator`).
- **An author is one person across links.** Everyone a person shares with
  can tell their links come from the same author. That is what an author is
  for, and it matters only for links posted in public.

### 7.3 Security

The payload is data and nothing in it runs.

- **It decodes in the page's content process,** in the sandbox. The
  payload is at most 16,000 characters, and inflating takes it a kilobyte
  at a time and stops at a fixed size, so a compression bomb ends there. Counts, field
  lengths and the schema are checked, and a payload that fails any check is
  refused whole. The parent checks again what Keep saves.
- **Share writes only what those checks pass.** It runs them on what it
  packs, and leaves out what says nothing: a reply that only moved its note,
  and a note on the page with no text. A reply is listed after the one it
  answers. A quote is at most as long as a note's text, 10,000 characters,
  and a longer highlight is shared by its first 10,000.
- **Notes are plain text,** set as text, never as HTML or markdown. Control
  characters and bidirectional overrides are removed, so a note can't make
  an address or a number read backwards.
- **Spoofing is the risk.** Notes draw in Sval's own interface, which
  people trust, so a stranger's link could put "Your account is locked, call
  …" on a bank's page. Shared notes are always marked as shared.
- **History:** Places stores the address a page loaded with, fragment
  directive and all, so a shared note would sit in history as plain text and
  sync. A small Gecko patch makes Places record an address without its
  fragment directive, `text=` included. Session history keeps it, so Back
  and Forward bring the highlights back. The new History design takes the
  same rule.
- **What the page learns:** that it scrolled, and that it narrowed when the
  sidebar opened. Never what a note says or where it is.

## 8. iPhone

The engine is the same crate, so notes reach the iPhone through the
shared folder.

### 8.1 First release

- **Show synced notes** on pages. The phone syncs the `markup` document
  with the others, and reads a page's notes through the engine's
  `markupJson` and `markupPagesJson`.
- **The page's address.** The desktop keeps notes under the page's address
  without the tracking parameters Firefox's strip-on-share lists name
  (§1), and the phone has none of those lists. A page on the phone shows
  the notes of the noted address that differs from it only by leaving out
  some of its query parameters, the one that keeps the most of them, else
  of its own address. A note on `item.php` is looked for on
  `item.php?id=2` too, where its text is seldom found, so nothing draws.
- **The Markup tab** is a capsule above the bar, "3 Markup Notes", on a
  page with notes. It opens a sheet drawn as the site menu is: Show Markup
  and Share Markup Notes, the link's notes under Shared notes with Keep
  Shared Notes, then To-dos, Comments, Highlights and Completed To-dos. A
  row opens its note on the page, a to-do's box checks it off, and a swipe
  deletes it, with Undo.
- **Open shared links.** With Sval as the default browser, a tapped link
  reaches Swift as a URL before anything loads. On a load Sval starts, a
  link from another app or a typed address, Swift takes the fragment
  directive off and hands WKWebView the rest, and the phone scrolls to the
  link's first note itself, since WebKit's own highlight of a text
  directive would double Sval's. A load a page starts goes as the page
  asked, its referrer and its standing kept: a fragment never reaches the
  server, and WebKit keeps the directive from the page's scripts. Either
  way the tab takes the notes, and the tab's address, its history and the
  tree leave the directive out. The notes are
  unpacked with the desktop's checks (§7.3) and held on the tab until Keep
  Shared Notes, which writes them as the desktop's Keep does. A shared
  note whose text the phone's matcher can't find isn't drawn: WebKit
  doesn't say whether it applied a link's text directives, which the
  desktop waits for. A link's note shows no app's mark.
- **Share** makes the link the desktop's Share makes (§7.1), with the
  page's own notes, in the system's share sheet. WebKit makes no text
  directives (`createTextDirectiveForRanges` is Gecko's), so the phone
  writes each note's quote, or a long quote's first and last five words.
  Notes too many for a link, or with no quote to point at, go as a
  `.sval` file.
- **Reply and to-dos.** A kept note's card answers with Reply, in the
  app's text prompt, and a to-do's box checks it off or opens it again,
  each a reply as the desktop writes one. The phone mints the user's
  author id with their first reply, as the desktop does with a first note.
- **Delete** removes a note with its replies, and its page's node with its
  last note. Undo writes them back as the document held them.
- **A private tab** shows notes, and keeps, deletes, replies and shares
  none, as a private window does.
- **Anchoring** is Sval's own JavaScript matcher for text quote selectors,
  a port of `SvalMarkupAnchors`, in Sval's isolated world
  (`.defaultClient`), where its other page scripts run. It reports a
  note's lines in CSS pixels from the document's top left, one box per
  line, and finds them again when the page's layout or size changes, or
  the page comes back from WebKit's back and forward cache.
- **Drawing is native.** WebKit has no anonymous content: anything inserted
  in the DOM is the page's to read, whatever world inserted it. Highlights,
  an element note's outline, each note's tab and the open note's card draw
  in a view inside the web view's scroll view, so they scroll and zoom with
  the page, in the desktop's colours and the Workspace's (§2.1). A tab
  sits at the visible page's leading edge, level with its note, larger
  than the desktop's for a finger. A note on the page as a whole stacks at
  the top. The card names what the note is, who wrote it and when, and
  shows its replies. The page under a highlight stays the page's to tap
  and select.
- **Not in the first release:** adding notes, editing one, Open All, and
  done to-dos on the page.

### 8.2 Second release

- The mode on the phone: an Add Note item in the text selection menu
  (`buildMenu`), a tap pins a note to an element, links don't fire, and the
  sidebar is a bottom sheet with the same tools and list.
- Cards drag with a finger. Offsets are from the anchor, so placements made
  on the desktop carry over.

## 9. Live sharing, later

A page marked up by two people live is a folder of its own, shared through
the storage provider. Each person writes their own file, as each device
does, with a key exchanged once, as pairing a device does. It needs no server
of Sval's, and needs both people on one provider. It is out of scope here.
WebRTC needs a signalling server, and a tailnet needs both people on it.

## 10. To verify before building

- Where iMessage, WhatsApp, Signal, Telegram, Slack, Discord and SMS stop
  making a long link tappable, or cut it, with a 4,000-character link.
- On the iPhone: that a native layer tracks scrolling and zooming smoothly.
- That anonymous content can draw a card the user drags and types in, as
  the element picker's bar takes clicks.

## 11. Out of scope

- Freehand ink.
- Notes inside frames.
- PDFs. The PDF viewer has its own editor, which saves into the file.
- Live sharing (§9).

## 12. Link sizes

Measured on a compact array (id, quote, prefix, suffix, note, time,
offset), deflated and base64url-encoded, with quotes and notes taken from
real prose. Characters per note, at 25 notes on a page:

| Note | Characters |
|---|---|
| A highlight | about 105 |
| A note of 150 characters | about 180 |
| A note of 500 characters | about 325 |

Full W3C JSON-LD is about twice the size, deflated, so it is the stored and
exported form only.

What fits, after about 150 characters for the page's address:

| Where | Limit | Highlights | Short notes | Paragraph notes |
|---|---|---|---|---|
| SMS | about 1,370 (AT&T refuses 10 segments) | 10 | 5 | 2 |
| Discord | 2,000 (4,000 with Nitro) | 16 | 9 | 4 |
| Telegram | 4,096 | 37 | 21 | 10 |
| WhatsApp | 4,096 in the Business API; the app's limit is unpublished | 37 or more | 21 or more | 10 or more |
| Slack | 40,000 | hundreds | 250 | 140 |
| iMessage, Signal | unpublished, thousands in practice | to be tested | to be tested | to be tested |

Gecko takes addresses up to 1 MB (`network.standard-url.max-length`), so
the browser is never the limit.
