# TB-US-125: macOS install prep doc (Apple Silicon, Track B)

**Status**: Completed
**Created**: 2026-12-14
**Completed**: 2026-12-14
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

- **`docs/install-on-mac.md`** written as a short prologue
  mirroring the WSL2 doc shape. Five numbered steps: Xcode CLT,
  Homebrew, brew-based prereqs, Ollama + model pull, hand-off
  to INSTALL.md Step 3 (clone). Mac-specific notes section
  (Track B only, `--host 127.0.0.1`, no CUDA step, brew-managed
  Ollama service). Troubleshooting table for the five most
  likely Mac-specific symptoms.
- **INSTALL.md Supported-environment**: OS bullet now has a
  Mac callout pointing at the new doc with the Track B
  constraint named explicitly. "Not tested" list now reads
  "macOS on Intel" rather than blanket-rejecting all macOS.

### AC verification
- **AC1**: Steps 1-5 of the Mac doc are self-contained for
  macOS-specific prep; Step 5 explicitly hands off to
  INSTALL.md Step 3 onward.
- **AC2**: Track B constraint named in the top-of-doc
  "What works / what doesn't" block, not buried.
- **AC3**: INSTALL.md callout rewritten to point Mac users
  at the new doc with the Track B note inline.
- **AC4**: Scrub pre-flight to be run before commit.

**Source**: Operator decision 2026-12-14 to extend
dress-rehearsal to macOS before publication:

> "first i want to do a clean install on the Mac, it a
> part of the dress rehersal"
>
> [followed by] "where is the mac install documentation?"

No Mac install documentation existed; INSTALL.md listed
macOS under "not tested." This story closes that gap.

## Story

As a Mac user wanting to install TrainingBench, I need a
prep guide that gets me from a stock macOS install
(Apple Silicon) to a terminal sitting in a project
directory — at which point INSTALL.md's Steps 3-7 (clone,
venv, configure, start, verify) take over. Step 1 of
INSTALL.md (apt-based) doesn't apply on macOS; Step 2
(Ollama via `curl … | sh` + zstd) is also Linux-specific.
The Mac doc owns the Mac-equivalent of INSTALL.md Steps
1-2, then hands off.

## Background

The WSL2 doc (`docs/install-on-windows-wsl2.md`, TB-US-118)
set the pattern: a short platform-specific prologue that
installs the OS-equivalent prereqs and hands off to the
main INSTALL.md. Mac needs the same treatment with
different tooling (Homebrew instead of apt, native Ollama
CLI instead of the Linux installer).

### Constraints for Mac

- **Apple Silicon only in v1 of this doc.** Intel Mac is
  not covered yet; could be added later if demand
  arises. Apple Silicon is `arm64`; PyTorch has native
  wheels for it.
- **Track B only.** TB's adapter training uses CUDA via
  `bitsandbytes`, which doesn't support Apple's Metal
  stack. Mac users install the Ollama-backed inference
  path. This is called out explicitly in the doc.
- **Install.sh's prereq-check error messages are
  Linux-specific** (recommend `sudo apt install ...`
  on failure). The Mac doc front-loads the brew
  install so the operator doesn't hit a confusing apt
  message mid-run.

## Scope

- **R1**: New doc `docs/install-on-mac.md` — short
  prologue covering macOS-specific prep.
- **R2**: Content:
  - Prerequisites (macOS 13+ on Apple Silicon)
  - Step 1: Install Xcode Command Line Tools (git)
  - Step 2: Install Homebrew (if not already present)
  - Step 3: Install TB prereqs via brew (python,
    tesseract, poppler)
  - Step 4: Install Ollama via brew + pull base model
  - Step 5: Clone TB, hand off to INSTALL.md Steps 3-7
  - Mac-specific notes: Track B only, `--host 127.0.0.1`
    bind, menu-bar Ollama service, Rosetta not needed
  - Troubleshooting: common Mac-specific issues
- **R3**: Update INSTALL.md's Supported-environment
  section to point macOS users at the new doc.

## Acceptance criteria

- **AC1**: A reader following `docs/install-on-mac.md`
  Steps 1-5 on a stock Apple Silicon macOS install
  lands in a TB project directory ready to run
  `./install.sh`. From there INSTALL.md's Step 3
  (clone) through Step 7 (verify) applies without
  Linux-specific friction.
- **AC2**: The doc explicitly notes Track B only (no
  adapter training on Mac) without being apologetic —
  Ollama-backed inference is a full workflow for Mac
  users.
- **AC3**: INSTALL.md Supported-environment bullet
  now says "macOS: see docs/install-on-mac.md"
  instead of "not tested."
- **AC4**: Scrub-targets pre-flight remains clean
  after this commit lands.

## Not in scope

- Intel Mac coverage. Separate story if demand arises.
- A Mac-specific flavor of `install.sh` (porting
  Linux-apt prereq messages to brew). Larger change;
  current install.sh's prereq-check will still fire on
  Mac if operator skipped the brew step, with a message
  the Mac doc prepares them for.
- Native GPU/Metal support for adapter training. That's
  a separate feature arc and would need `bitsandbytes`
  work upstream.
- Testing on multiple macOS versions. Target macOS 13
  (Ventura) and newer; older versions may work but
  aren't validated.

## Design notes

### Why not fold Mac into INSTALL.md

INSTALL.md is already Linux/Debian-shaped. Adding Mac
conditionals inline would clutter the walkthrough.
Separate prologue keeps each platform's story focused;
INSTALL.md's Step 3+ stays OS-neutral.

### Why Homebrew, not nixpkgs/MacPorts

Homebrew is the de facto Mac dev-tool package manager.
Fewer variables to document.

### Ollama via brew vs native app

`brew install ollama` installs the CLI and a background
service; equivalent to the Linux systemd-managed setup.
The `.dmg` native app adds a menu-bar UI that's nice but
not needed for TB. Doc uses brew path to match the
WSL2 doc's "run it like a service" pattern.

## Related

- Pattern-mate: TB-US-118 (WSL2 install prep doc). Same
  prologue shape.
- Composes with TB-US-124 (pre-publish scrub) as part of
  pre-launch platform-coverage work.
- Doc-only change; no version bump per TB-US-122
  convention.
