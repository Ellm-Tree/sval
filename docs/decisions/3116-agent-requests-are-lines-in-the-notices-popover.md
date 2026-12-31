# 3116. An agent's request is a line in the notices popover of every window

**Status:** Accepted on 2026-12-07.

## Context

An agent asks the user to pair it, and asks before it visits a new site,
sends what it typed, uploads, downloads or opens an app. The agent's call
waits until the user answers.

An agent's own window opens behind the user's, so the agent never takes the
user's focus. A question asked in that window sits where the user can't see
it. A window-modal dialog over the user's own window shows, but it blocks
the window the user is browsing in, and two questions wait one behind the
other.

## Decision

- **Every request is a line in the notices popover** of every browser
  window that is not private: the pairing request and every site, write,
  file, console, Markup and apps question. A line holds everything the
  answer needs: the question, what it names, its choices and its buttons.
- **The popover opens itself in the window the user is using**, without
  taking the focus, and stays open until the user answers or closes it. The
  notices button stays badged while a request waits. When Sval is in the
  background, Sval raises its window and the Dock or taskbar signals.
- **An answer in one window answers it in every window.** Several requests
  show at once, oldest first.
- **A question about an agent's page is tied to the agent's window.** That
  window closing withdraws the question unanswered, since what it asks about
  goes with it. Nobody answered, so nothing is recorded.
- **Allow waits out the delay of the permission prompts**, since both open in
  the same place. Deny never waits. Which window is in front plays no part,
  because a press on a popover leaves its window behind on macOS, and an Allow
  that waited for the front would never enable there.
- **A saved answer settles every waiting request it decides.** Asking again
  about what the user just allowed for the site would teach them to click
  without reading.

## Consequences

- A request never blocks the window the user browses in, and the user can
  answer it from any window.
- Closing the popover answers nothing. The request waits until the user
  answers it or the agent's wait runs out.
- A private window shows no request: an agent has no business there.
