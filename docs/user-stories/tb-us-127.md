# TB-US-127: Reorganize docs into topic subdirectories

**Status**: Completed
**Created**: 2026-12-15
**Completed**: 2026-12-15
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator decision 2026-12-15 after the
methodology-doc work:

> "i think there should be a directory for project
> management documentation. i may want to put other docs
> there. also, the same for installation. will be adding
> the linux install soon."

## Story

As the TrainingBench maintainer about to add more docs
in two growing areas — project management and platform-
specific install guides — I want each area under its
own subdirectory so the top-level `docs/` stays
readable and new siblings have an obvious home.

## Background

Three docs had grown up at the `docs/` top level in
parallel but share clear topical groupings:

| Topic | Docs |
|---|---|
| Install prologues | `install-on-mac.md`, `install-on-windows-wsl2.md` |
| PM methodology | `project-management.md` |

Each is poised to grow. The operator plans a Linux-
specific install doc; more PM docs are implied by the
"other docs there" comment. Flat `docs/install-on-*`
names would get noisy; nested `docs/install/*` and
`docs/project-management/*` scale better.

## Scope

- **R1**: Create directories `docs/install/` and
  `docs/project-management/`.
- **R2**: Move the three docs with `git mv` so history
  is preserved:
  - `docs/install-on-mac.md` → `docs/install/mac.md`
  - `docs/install-on-windows-wsl2.md` →
    `docs/install/windows-wsl2.md`
  - `docs/project-management.md` →
    `docs/project-management/methodology.md`
- **R3**: `INSTALL.md` stays at repo root per the
  README/INSTALL/LICENSE/CONTRIBUTING convention. The
  OS-bullet links to the moved platform-specific docs
  update to their new paths.
- **R4**: Update all cross-references across the repo:
  - `README.md` Documentation list
  - `CONTRIBUTING.md` methodology pointers
  - `INSTALL.md` Supported-environment OS bullet
  - Within the moved docs: `../INSTALL.md` becomes
    `../../INSTALL.md` (one directory deeper)
  - Story files that reference the old paths
    (TB-US-118, 124, 125, 126) — path refs updated in
    place
- **R5**: Update operator-local
  `projmgmt/docs/launch-readiness/test-phase-operator-notes.md`
  to the new path (that doc references the WSL2 install
  guide).
- **R6**: Scrub pre-flight stays clean after the move.

## Acceptance criteria

- **AC1**: `ls docs/install/` lists `mac.md` and
  `windows-wsl2.md`. `ls docs/project-management/`
  lists `methodology.md`.
- **AC2**: `grep -rn "install-on-mac\|install-on-windows-wsl2\|docs/project-management\.md"`
  across the repo returns zero matches (all refs
  updated).
- **AC3**: README and CONTRIBUTING links open the moved
  files correctly on GitHub (relative paths resolve).
- **AC4**: Moved docs' internal `[INSTALL.md]` links
  resolve correctly from the new depth.
- **AC5**: Scrub pre-flight is clean.

## Not in scope

- Moving `INSTALL.md` itself under `docs/install/`.
  README-adjacent top-level docs (`README.md`,
  `INSTALL.md`, `LICENSE`, `CONTRIBUTING.md`,
  `CODE_OF_CONDUCT.md`, `SECURITY.md`) stay at root
  per the common open-source convention. INSTALL.md
  remains the authoritative Linux install walkthrough;
  future Linux-flavored install docs can join
  `docs/install/` as siblings (e.g., Fedora, Arch)
  without disturbing the root file.
- Adding README-style index files inside the new
  subdirectories. Can be added when there's enough
  content to warrant indexing (probably when the Linux
  install doc lands and `docs/install/` has 3+ files).

## Design notes

### Why keep INSTALL.md at root

Standard open-source convention: `README.md`,
`INSTALL.md`, `LICENSE`, `CONTRIBUTING.md` are
root-level. Package managers, IDE plugins, and
onboarding tools all look for `INSTALL.md` at the
project root. Moving it would reduce discoverability
for marginal gain.

### Why `methodology.md`, not `README.md`, in project-management/

A reader clicking into `docs/project-management/` on
GitHub sees a file listing; a `README.md` would render
as the directory's default view. For now there's only
one doc; `methodology.md` is explicit about what the
file is. When a second PM doc joins, a `README.md`
index can be added without renaming `methodology.md`.

## Related

- Companion to TB-US-125 (Mac install) and TB-US-126
  (methodology doc) — the operator's trigger was
  adding more docs and wanting a home for them.
- Doc-only change; no version bump per TB-US-122.
