# TB-US-NNN: <one-line imperative title>

<!--
How to use this template:

1. Copy this file to `docs/project-management/user-stories/tb-us-NNN.md` where NNN is the
   next available number (zero-padded to three digits — 001, 002, 010,
   100). The filename is exactly the story ID, lowercased, with no
   descriptive slug.
2. Fill in every section. If a section genuinely doesn't apply, write
   "N/A" with a one-line reason — don't just delete it.
3. Open a draft PR with the story file alone, before you write code.
   Land the story first so the requirements are reviewable on their own.
4. Code commits that implement the story should reference it by ID in
   the commit message body (not the subject line).
5. When the story is complete: tick every requirement and acceptance
   criterion, fill in the commit hash(es) at the top, and change Status
   to Completed.

Status values: Proposed | In Progress | Completed | Deferred | Withdrawn
-->

**Status**: Proposed
**Created**: YYYY-MM-DD
**Author**: <name or handle>
**Commit hash(es)**: <filled in on completion>

## Story

As a <role>, I want <capability>, so that <benefit>.

## Background

What problem this solves. Why it's worth doing now. Relevant context
the reader needs but won't get from the requirements alone. Link to
related discussions, prior art, or commits as useful.

## Requirements

The shippable surface of the story, broken into independently verifiable
pieces. Keep each requirement small enough that a reviewer can tell at
a glance whether it's done.

- [ ] R1: <requirement>
- [ ] R2: <requirement>
- [ ] R3: <requirement>

## Acceptance Criteria

Observable behavior. If you can't write a test or a clear "does this
work?" demonstration for a criterion, sharpen it.

- [ ] AC1: <observable behavior>
- [ ] AC2: <observable behavior>

## Design Notes

Decisions made along the way worth keeping. Trade-offs considered, paths
not taken, references to relevant code locations (`file.py:123`),
constraints discovered late.

## Out of Scope

Things adjacent to this story that someone might expect, but that
explicitly belong to a different story (link to it if it exists). This
section is the early-warning system for scope creep.

## Related

- Other stories: TB-US-NNN
- PRs / commits: <link>
- External: <link>
