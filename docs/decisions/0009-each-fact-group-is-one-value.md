# 0009. Each fact group is one value

**Status:** Accepted on 2026-12-16. Specified in
`2026-09-24-sval-browser-design.md`, §5.1.

## Context

A node whose whole state is one value makes renaming, moving, pinning and
recolouring compete, and a rename loses to an unrelated pin.

## Decision

Content, placement, lifecycle and appearance, and a Satellite Feed's source,
are each one value in the node's Loro map, and each merges on its own. Of two
edits to one group, the one Loro orders later stands: its Lamport clock, then
the device's peer id on a tie. Appearance (colour, emoji, a tab's label) is
its own group for the same reason as lifecycle. A group's `_at` and `_by`
travel in its value as labels and decide nothing.

## Consequences

Unrelated acts on two devices never lose to each other. Two edits to one
group keep one of them, the same one on every device, whatever either
device's clock reads. A mutator that changes one field writes the whole group
(decision 0010).
