# 0124. An answer covers one action, or the site for good

**Status:** Accepted on 2026-10-18.

## Context

The write alert of
[0073](0073-agent-tools-site-policy-and-the-write-gate.md) asks the user about
an agent's writes. An alert that offers several lifetimes for an answer, such
as until the tab leaves the page, until the agent disconnects, or always,
leaves the user unable to tell from the button what their click covers. The
user also needs a way to refuse a site for good from the alert.

## Decision

- **Allow and Deny answer for the action in front of the user**: the writes
  the alert lists. The next write, from the same page or the next click, is
  asked about again.
- **"Always allow writes on <site>"** sets the site's Make changes to Allow,
  and **"Always deny writes on <site>"** sets it to Deny, in the agent's
  policy. Only Settings undoes either.
- **An answer records only what it names.** Every permission is a question
  of its own, answered Ask, Allow or Deny, and no answer sets another. The
  write alert's Always choices leave the site's Open pages as it was, and
  the new-site alert's Allow, Allow all sites and Deny set Open pages alone,
  leaving Make changes asking. A bundled level, such as one that allows
  reading and denies changes, is rejected: choosing it to allow one thing
  denies another the user was never asked about, and the user then finds
  writes refused with no question asked.
- No answer is scoped to a page, a task, a connection or a session.
- A site the user blocked while the alert was up stays blocked: Always deny
  never touches it.

## Consequences

- A page that writes repeatedly, such as an autosave, raises an alert per
  write until the user chooses Always allow or Always deny.
- A write the page sends while an alert is up is asked about in an alert of
  its own once that one is answered.
