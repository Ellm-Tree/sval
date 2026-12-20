# 0010. Whole-group replacement

**Status:** Accepted on 2026-10-07.

## Context

A fact group could be merged field by field.

## Decision

The group is the unit of merge. The value Loro orders later replaces the
other whole (decision 0009).

## Consequences

Merging field by field would split one act, such as a navigation that sets a
tab's address and title together, across two devices' edits. A mutator that
changes one field writes the whole group, which is why the engine has
`setContent`.
