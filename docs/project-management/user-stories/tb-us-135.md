# TB-US-135: Install footprint map — at-a-glance reference of what lives where

**Status**: Completed
**Created**: 2026-12-18
**Completed**: 2026-12-18
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator ask 2026-12-18 after the TB-US-134
correction on Ollama's Linux layout:

> "we do need a map of components and where they live regarding
> global or local. this is most helpful in understanding the
> system."

## Story

As someone trying to understand TrainingBench's install
footprint at a glance, I want a structured reference — a
tree-shaped visual plus per-component tables — not just prose.
INSTALL.md's narrative "Install footprint" section explains the
shape; this map lets me look up "where does X live on platform
Y?" without re-reading three paragraphs.

## Background

TB-US-134 added prose coverage of the local-vs-global partition
to INSTALL.md. The TB-US-134 amendment caught that Linux
Ollama is system-wide, not user-scoped, which flipped Ollama's
bucket in the Linux column. That correction surfaced the
underlying issue: readers need a reference, not just prose.
Prose gets re-read; a map gets consulted.

## Scope

- **R1**: New doc `docs/install/footprint-map.md`.
- **R2**: Content:
  - Opening: scope-level framing (machine, user, project).
  - Tree-shaped visual: each scope level as a bracketed block
    with the paths nested under it. Platform tags inline
    (`[Linux]`, `[Mac]`, `[all]`).
  - Per-scope detail tables: columns Component / Linux path /
    Mac path / Notes. One table per scope.
  - "When to reach for this map": brief pointers (clean
    uninstall, second-install planning, disk layout on
    headless servers).
- **R3**: Pointer from INSTALL.md's "Install footprint"
  section to the new doc.
- **R4**: Doc-only; no version bump per TB-US-122. Scrub
  pre-flight clean.

## Acceptance criteria

- **AC1**: `docs/install/footprint-map.md` exists with three
  scope-level sections (machine-global, user-global,
  project-local).
- **AC2**: Each section includes both a tree-shaped visual
  and a table.
- **AC3**: Platform differences (Linux vs Mac) are visible at
  a glance — e.g., Ollama binary rows show both paths.
- **AC4**: INSTALL.md's Install-footprint section has a
  prominent pointer to the map doc.
- **AC5**: Scrub pre-flight clean.

## Not in scope

- A Windows-WSL2-specific column. WSL2 is Ubuntu Linux
  underneath; the Linux column applies. If WSL2-specific
  footprint details surface during testing (e.g., networking-
  related caches), amend later.
- An "intel Mac" column. Not yet validated; Apple Silicon
  column stands in for Mac.
- Per-version variants of paths (e.g., Python 3.11 vs 3.12
  installed to slightly different Ubuntu paths). The map uses
  representative paths; detail lives in the platform
  walkthroughs.

## Design notes

### Why a separate doc

INSTALL.md is the overview+router. Embedding ~100 lines of
detailed path tables would bloat the overview. A sibling doc
under `docs/install/` is a natural home — if someone's clicked
into `docs/install/` to pick a platform walkthrough, the
footprint map is right there.

### Tree + tables, not just tables

Tree view answers "what's roughly where" in two seconds.
Tables answer "what's the exact path for component X on
platform Y." Different reader questions, different formats.
Both in the same doc so one click answers both.

## Related

- Companion to TB-US-134 (prose section in INSTALL.md). The
  map doc is the detailed reference; TB-US-134's section is
  the shape summary.
