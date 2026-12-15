# TB-US-128: Move user-stories/ under project-management/

**Status**: Completed
**Created**: 2026-12-15
**Completed**: 2026-12-15
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator decision 2026-12-15 after the
docs-reorg work in TB-US-127:

> "i think the folder for user stories should go under
> project management, after all that's what stories are
> for"

## Story

As a reader navigating TB's documentation, I want the
user-stories folder — the raw material the PM methodology
describes — to live alongside the methodology doc that
explains it. Finding `docs/project-management/user-stories/`
one level under the PM topic is more coherent than having
stories at the `docs/` top level while the methodology
that governs them sits in a sibling directory.

## Background

TB-US-127 created `docs/project-management/` and put
`methodology.md` inside it. `docs/user-stories/` stayed
at the top level — an artifact of history, since stories
predate the PM topic directory. Semantically, stories
are PM content; co-locating them under
`docs/project-management/` tightens the structure.

## Scope

- **R1**: `git mv docs/user-stories
  docs/project-management/user-stories` to preserve git
  history across all 100+ story files.
- **R2**: Update every reference to `docs/user-stories`
  across the repo (markdown docs, Python scripts, bash
  scripts, story files cross-referencing other stories).
- **R3**: Run the scrub pre-flight after the move and
  confirm clean.

## Acceptance criteria

- **AC1**: `ls docs/project-management/` lists
  `methodology.md` and `user-stories/`.
- **AC2**: `ls docs/user-stories` fails — the old path
  no longer exists.
- **AC3**: `grep -rn "docs/user-stories[^/]"` across the
  repo returns zero matches (all refs updated).
- **AC4**: GitHub-rendered links in README.md and
  CONTRIBUTING.md resolve to the new location.
- **AC5**: Scrub pre-flight is clean.

## Not in scope

- Moving `BACKLOG.md` under `docs/project-management/`.
  README/BACKLOG-style root-level docs stay at the repo
  root per the common open-source convention
  (TB-US-127 made the same call for INSTALL.md).
- Introducing a `README.md` index inside
  `docs/project-management/user-stories/`. The directory
  listing is the index for now; could be added later
  if a curated entry point is useful.

## Design notes

### Why not leave stories at top level

They're PM content. Having `docs/user-stories/` next to
`docs/project-management/methodology.md` was a layout
inherited from before the PM topic directory existed.
The operator caught the inconsistency during the
TB-US-127 reorg.

### Why keep BACKLOG.md at root

BACKLOG.md is a frequently-touched, often-skimmed
status file — operators checking "what's being worked
on" find it fastest at the repo root. The individual
story files, by contrast, are referenced mostly by
commit messages and in-doc links rather than browsed.
Different access patterns, different placements.

## Related

- Companion to TB-US-127 (initial docs reorg).
- Doc-only change; no version bump per TB-US-122.
