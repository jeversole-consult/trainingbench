# TB-US-131: Flag the CLI-only install sequence up front in INSTALL.md

**Status**: Completed
**Created**: 2026-12-17
**Completed**: 2026-12-17
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator observation 2026-12-17 preparing the
Linux Track A dress-rehearsal on homelabAI:

> "the entire install happens in the CLI. the gui comes alive
> once the TB server is up and running"

## Story

As a new TrainingBench installer who comes from a GUI-wizard
expectation of software installs — think Mac App Store, MSI,
or any JetBrains-style IDE installer — I want INSTALL.md to
set expectations up front that the install is all terminal
work and that the web UI only appears after I start the
backend. Otherwise I may stare at the install guide waiting
for a GUI to pop up, or wonder whether I've skipped something.

## Background

INSTALL.md is organized around a numbered sequence of CLI
commands (apt, curl, git, python, uvicorn). An experienced
Linux user absorbs this implicitly. A reader whose install
reference frame is "double-click the .dmg and follow the
wizard" may not. This surfaced during the Linux Track A
test prep: the operator caught that the GUI only comes
alive at Step 6, and flagged that this isn't obvious from
the doc.

The web UI is a legitimate part of TB, so a reader expecting
a graphical experience isn't wrong to anticipate one — just
misaligned about when it shows up.

## Scope

- **R1**: Add a short "What to expect" section to INSTALL.md
  immediately before "Two install paths." Content: the
  entire install is CLI; the web UI is reached via a browser
  after Step 6 (Start the backend) brings up the backend.
- **R2**: Flag the headless-server case inline (no local
  browser → SSH tunnel, GUI console on the server, or
  reverse proxy). Keep brief; detailed headless-access guide
  is a separate story if the operator wants it.

## Acceptance criteria

- **AC1**: `INSTALL.md` has a top-of-document "What to
  expect" section that names "CLI-only install" and "web UI
  after Step 6" explicitly.
- **AC2**: Headless-server case is mentioned with the three
  common access paths (local browser on console, SSH tunnel,
  reverse proxy).
- **AC3**: Scrub pre-flight clean.

## Not in scope

- Full headless-server access guide (SSH tunnel command
  patterns, reverse-proxy recipes, Cloudflare setup, etc.).
  Mentioned briefly here; full treatment is a separate
  story if operator wants it when the public launch happens.
- Platform prep docs (mac.md, windows-wsl2.md, linux.md)
  updates. Those already have their own "what to expect"
  framing per-platform; the CLI-only note in INSTALL.md
  reaches readers of all three since they hand off to
  INSTALL.md.
- `./install.sh` behavior changes. The script is correctly
  CLI-only; this story is about reader expectations, not
  the script.

## Design notes

### Why not fold into "Two install paths"

"Two install paths" is about choosing between `./install.sh`
and manual walkthrough. "What to expect" is about the
overall shape of the install experience — different lens.
Separating them keeps each section focused.

### Why not mention the GUI console / SSH tunnel inline per-step

The access-mode choice is a one-time decision up-front, not
a per-step concern. A single callout in "What to expect"
sets the frame; the rest of the doc assumes the operator
has picked their path.

## Related

- Operator flag source: 2026-12-17, during Linux Track A
  dress-rehearsal prep on homelabAI.
- Doc-only; no version bump per TB-US-122.
