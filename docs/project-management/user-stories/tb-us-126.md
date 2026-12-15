# TB-US-126: Document the project management methodology

**Status**: Completed
**Created**: 2026-12-14
**Completed**: 2026-12-14
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

- **`docs/project-management/methodology.md`** written. Structure
  follows the Scope outline: Why story-driven → story
  mechanics (file layout, structure template, numbering)
  → status lifecycle (four values, strict vocabulary,
  amendment pattern) → story shapes (umbrella, phase-
  split, coordinator; no epics) → relationship to code
  (commit messages, version bumps, code comments) →
  related conventions (scrub cycle, operator-local
  projmgmt) → honest tradeoffs section → finding-your-way
  tips (grep patterns for navigating stories).
- **`README.md` Documentation list**: new bullet pointing
  at `docs/project-management/methodology.md` with a one-line
  description.
- **`CONTRIBUTING.md` "How work actually happens here"**:
  rewritten the intro to defer to the methodology doc as
  the authoritative source, then a short 5-step summary
  for readers who want the quick version here. Removed
  the stale "Proposed" status label (now "Backlog") and
  the pointer to operator-local memory files (not
  publicly accessible).

### AC verification
- **AC1**: `docs/project-management/methodology.md` explains
  TB-US-NNN references, file locations, and story
  structure in the first three sections.
- **AC2**: Status lifecycle section names the four
  values and the "stories are permanent" principle
  explicitly.
- **AC3**: "Story shapes beyond the simple case"
  section documents umbrella, phase-split, coordinator
  with when-to-use guidance; includes the explicit
  "No 'epics'" statement.
- **AC4**: README's Documentation list has the new
  bullet.
- **AC5**: CONTRIBUTING.md's "How work actually happens
  here" now defers to the methodology doc.
- **AC6**: Scrub pre-flight to be run before commit.

**Source**: Operator finding 2026-12-14 during Mac install
doc work:

> "i just noticed a gap in the documentation i want to
> fill. as i read the documentation it refers to user
> stories often. lets say whenever it is related and
> almost everything is related to a story. i do not
> believe we have any documentation on the project
> management methodology i am using."

## Story

As a reader (contributor, downstream user, future self)
encountering TrainingBench's documentation for the first
time, I keep seeing references to stories — `TB-US-NNN`
in commit messages, "see TB-US-XYZ" in design notes,
"Completed per TB-US-ABC" in troubleshooting rows — but
no single doc explains what a story *is*, how the lifecycle
works, or why stories carry the weight they do in this
project. I need a methodology doc that collects the
conventions in one place.

## Background

TrainingBench's development is story-driven. The principle
is already named in README ("TrainingBench's development
is story-driven — see docs/project-management/user-stories/"), but the WHAT
and HOW aren't documented. A reader has to infer the
conventions from reading many stories.

The conventions that exist and should be documented:

1. **Story is the atomic unit of work.** Every committed
   change traces to a story file.
2. **Stories are permanent.** Lifecycle is status
   transitions (Backlog → In Progress → Completed →
   Retired), not deletions.
3. **Status vocabulary is strict.** Four values only; one
   index-file per status; 1:1 mapping.
4. **Standard story structure.** Frontmatter + Story /
   Background / Scope (R1/R2/...) / Acceptance criteria
   (AC1/AC2/...) / Not in scope / Design notes / Related.
5. **Amendments walk back without rewriting history.**
   Completed stories gain an "Amendment (date)" section
   when scope expands or an initial fix proves incorrect.
6. **Story shapes beyond the single-story case.**
   Umbrella stories for adjacent tweaks, phase-split
   stories for multi-phase initiatives, coordinator
   stories for multi-story arcs (deliberately no
   "epics" artifact).
7. **Commit messages reference the story.**
   `TB-US-NNN: <subject>` is the convention.
8. **Version bumps follow TB-US-122's pre-launch rule.**
9. **Pre-launch scrub cycle** via `.scrub-targets` +
   `publish-redacted.sh` is part of the story workflow,
   not a separate thing.

All of this lives in the operator's head or scattered
across individual story design-notes. A reader shouldn't
have to reverse-engineer it.

## Scope

- **R1**: New doc `docs/project-management/methodology.md` that
  consolidates the methodology. Target audience: anyone
  reading the repo who sees a story reference and wants
  to know what it means and how the system works.
- **R2**: Content sections (order matters for reading
  flow):
  1. Overview — why story-driven, what a story is.
  2. Story mechanics — file location, numbering,
     structure template.
  3. Status lifecycle — four values, transitions,
     amendments.
  4. Story shapes — single, umbrella, phase-split,
     coordinator.
  5. Relationship to code — commit messages, version
     bumps, code-comment references.
  6. Related conventions — scrub cycle, operator-local
     projmgmt artifacts.
  7. Why this way — honest "we skip X because" section.
- **R3**: Update `README.md`'s "Contribute" section to
  link the new doc.
- **R4**: Update `CONTRIBUTING.md` to reference the
  methodology doc at the "how to contribute" entry
  point.

## Acceptance criteria

- **AC1**: A reader with no prior context can read
  `docs/project-management/methodology.md` and understand what a
  TB-US-NNN reference means, how to find the
  corresponding story file, and how the story file is
  structured.
- **AC2**: The doc explicitly names the status
  vocabulary and the "stories are permanent" principle.
- **AC3**: The three non-single story shapes (umbrella,
  phase-split, coordinator) are each explained with
  when to use which, and the doc explicitly says
  "no epics."
- **AC4**: README's Contribute section links to the new
  doc.
- **AC5**: CONTRIBUTING.md references the methodology
  doc from a visible "how we work" entry point.
- **AC6**: Scrub pre-flight remains clean after this
  commit.

## Not in scope

- Operator-local PM-dashboard mechanics. The
  `projmgmt/` repo is operator-local; the public doc
  describes story mechanics as they manifest in TB's
  repo, not the tooling behind them.
- Claude-Code-specific workflow notes (e.g., "WIP is
  arc-scoped when working with an AI pair"). Too
  implementation-flavored for a public methodology doc.
- A formal Request-For-Change template separate from
  stories. We don't have one; stories carry that weight.
- Automation (pre-commit hooks that enforce commit
  message format, story-file linting, etc.). Could
  come later; methodology doc should describe the
  pattern first.

## Design notes

### Why not fold into README

README is a quick orientation + install pitch. Adding
~300 lines of methodology detail there would bury the
install guidance. The methodology doc is for readers
who've decided they care about the development model;
README is for readers deciding whether they do.

### Why not fold into CONTRIBUTING

CONTRIBUTING.md is reasonable for contribution-flow
notes (how to submit a PR, coding conventions, etc.),
but the methodology is broader — it explains how to
*read* TrainingBench, not just how to contribute to it.
CONTRIBUTING.md will reference the new doc rather than
duplicate it.

### Why "project management," not "development methodology"

The operator's framing was "project management
methodology I am using." Keeping that framing makes
the title searchable by someone who'd use that phrase.
"Development methodology" could imply coding-style
conventions (which live elsewhere).

## Related

- README.md currently says "TrainingBench's development
  is story-driven — see docs/project-management/user-stories/" but
  provides no further explanation. This doc closes that
  pointer loop.
- Composes with TB-US-118 / TB-US-125 as part of the
  pre-launch documentation-polish arc.
- Doc-only change; no version bump per TB-US-122.
