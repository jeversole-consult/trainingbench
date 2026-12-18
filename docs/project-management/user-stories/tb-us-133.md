# TB-US-133: Consolidate install docs under docs/install/; INSTALL.md becomes overview + router

**Status**: Completed
**Created**: 2026-12-18
**Completed**: 2026-12-18
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator direction 2026-12-18:

> "having the install documents scattered across directories is
> confusing"
>
> [when I offered three options] "here's what the install.md
> needs to do at the root. it needs to provide the overview of
> how the install works across the platforms, and then point to
> the platform for the user to select."

## Story

As a reader navigating TrainingBench's install documentation, I
want all per-platform walkthroughs to live in a single place
(`docs/install/`) with `INSTALL.md` at the repo root acting as a
short overview + router. The previous arrangement — Ubuntu
walkthrough at `INSTALL.md`, Mac/WSL2 prologues under
`docs/install/` — made readers hunt between directories to find
their platform's install guidance.

## Background

TB-US-127 placed `docs/install/mac.md` and
`docs/install/windows-wsl2.md` as prologues that handed off to
`INSTALL.md` for the shared steps. The decision kept `INSTALL.md`
at root per the open-source convention (README / INSTALL /
LICENSE / CONTRIBUTING at root). After TB-US-132 removed the
unvalidated `docs/install/linux.md`, the `docs/install/` folder
contained only Mac and WSL2 — two platforms — while the Linux
walkthrough sat separately at the root. The asymmetry became
clear enough that the operator flagged it as confusing.

Resolution: consolidate everything. Ubuntu walkthrough moves
into `docs/install/` alongside Mac and WSL2. INSTALL.md at root
is repurposed as an overview + router.

## Scope

- **R1**: `git mv INSTALL.md docs/install/linux-ubuntu.md` to
  preserve history.
- **R2**: Write a new `INSTALL.md` at the repo root:
  - What the install looks like at a high level (CLI-driven,
    web UI post-start).
  - Platform picker table (Linux / Windows-WSL2 / macOS) with
    links to the per-platform walkthrough.
  - "Not yet validated" distros called out honestly.
  - Track A vs Track B framing explained up front.
  - Shared seven-step shape summarized.
  - Headless-server access options (console / SSH tunnel /
    reverse proxy).
  - First-run credentials (admin/changeme, tbench/changeme).
  - Pointers to troubleshooting, env-var ref, methodology doc.
- **R3**: Update `docs/install/mac.md` and
  `docs/install/windows-wsl2.md` to reference
  `linux-ubuntu.md` (same directory) wherever they used to
  reference `../../INSTALL.md`. Clean up prose/heading
  references ("INSTALL.md Step N" → "Step N of the walkthrough"
  or similar, since "INSTALL.md" no longer means the Ubuntu
  walkthrough).
- **R4**: Update README.md's Documentation list bullet for
  `INSTALL.md` to describe it as the overview+router, not the
  walkthrough.
- **R5**: Scrub pre-flight clean. Doc-only; no version bump per
  TB-US-122.

## Acceptance criteria

- **AC1**: `docs/install/` contains three per-platform
  walkthroughs: `linux-ubuntu.md`, `mac.md`, `windows-wsl2.md`.
  No other install docs scattered elsewhere.
- **AC2**: `INSTALL.md` at repo root is an overview + router,
  not a walkthrough.
- **AC3**: The platform-picker table in `INSTALL.md` has
  working links to the three walkthroughs.
- **AC4**: Mac and WSL2 docs no longer reference
  `../../INSTALL.md`; references go to `linux-ubuntu.md`
  (same directory).
- **AC5**: README's Documentation bullet describes
  `INSTALL.md` as overview+router, not walkthrough.
- **AC6**: `git log` on the moved file shows the preceding
  history (rename detection intact).
- **AC7**: Scrub pre-flight clean.

## Not in scope

- Updating historical TB-US story references to
  `INSTALL.md`. Those stories reference the file as it was at
  the time; the file still exists (new content). Historical
  accuracy preserved by not touching them.
- `backend/api/main.py` `INSTALL.md` references (if any).
  These are typically version comments; a follow-up grep-and-
  update if any prove misleading.
- `docs/release/*` and `docs/pages/*` references. Those are
  release-rehearsal notes and docs-site pages; they'll be
  updated if/when the content they describe is republished.
- Adding a `docs/install/README.md` index file. INSTALL.md at
  the root serves the index role; a duplicate inside the
  directory would be redundant.

## Design notes

### Why not fully abandon INSTALL.md at root

GitHub, package managers, IDE plugins, and "where do I start"
onboarding tools all look for `INSTALL.md` at the project
root. Keeping it as an overview+router preserves that
discoverability while letting the actual walkthroughs live
with their siblings.

### Why "linux-ubuntu.md" as the filename

Three-way naming: `linux-ubuntu.md` is specific (Ubuntu +
Debian, which share apt syntax), consistent with `mac.md`
being Apple-Silicon-specific and `windows-wsl2.md` being WSL2-
specific. A generic `linux.md` would re-invite the "which
Linux?" ambiguity TB-US-132 just cleared up.

### Walking back TB-US-127's "keep INSTALL.md at root" decision

TB-US-127 chose to keep INSTALL.md at root unchanged. Two
later observations (asymmetry after TB-US-132, operator
feedback about scatter) walked that decision back. The
"stories are permanent" principle means TB-US-127 stays
Completed as filed; this story records the course
correction.

## Related

- Supersedes TB-US-127's "INSTALL.md at root stays unchanged"
  design note. TB-US-127 stays Completed; a reader following
  the arc hits both stories and sees the evolution.
- Composes with TB-US-132 (deleted linux.md) and TB-US-131
  (CLI-only install framing) as the install-docs polish
  trio before publish.
