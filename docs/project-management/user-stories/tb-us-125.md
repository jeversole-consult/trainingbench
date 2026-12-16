# TB-US-125: macOS install prep doc (Apple Silicon, Track B)

**Status**: Completed
**Created**: 2026-12-14
**Completed**: 2026-12-14 (initial); 2026-12-14 (orientation amendment); 2026-12-15 (Step 1 + 2 install-friction amendment); 2026-12-16 (Step 3 Python-symlink amendment)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-16)

Operator flag during the dress-rehearsal:

> "this python install was difficult and we need to point this
> out in the documentation, this is the kind of thing that can
> really discourage the installer"

What the operator hit: `brew install python@3.13` installs a
keg-only formula with versioned binaries only (`python3.13`,
`pip3.13`), no unversioned `python3` symlink. After the install,
`which python3` still returns `/usr/bin/python3` (system 3.9),
which is too old for TB. The initial Step 3 wording — "add
Homebrew's Python to your PATH ahead of the system Python" —
was handwavy and misleading, since even with the correct PATH
order the bare name `python3` doesn't resolve to a brew entry.

Session-level debugging also detoured through:
- Attempting `brew install python` (installed `python@3.15` as
  the current default, ahead of TB's verified 3.11–3.13 range)
- `brew unlink python@3.15` + `brew link --force --overwrite
  python@3.13` — the "Already linked" warning on a keg-only
  formula is misleading; it doesn't actually create the
  unversioned `python3` symlink
- Final working path: manual `ln -sf` of
  `/opt/homebrew/opt/python@3.13/bin/python3.13` →
  `/opt/homebrew/bin/python3` (same for pip)

Patched Step 3 of `docs/install/mac.md` with:
- A prominent **"Python on Mac has a surprise"** callout
  explaining WHY `which python3` still returns `/usr/bin/python3`
  after the brew install (keg-only formula, no unversioned
  symlink).
- The **two-line `ln -sf` fix** as the primary recommended
  path (with `hash -r` to clear zsh's command cache).
- A **"Why not `brew install python`"** subsection explaining
  that the unversioned formula installs whatever current-default
  Python is, which may be newer than TB's verified range.
- A **recovery subsection** for operators who already hit the
  `brew install python` detour.
- Verify commands for `tesseract` and `pdftoppm` at the end.

The initial doc's one sentence about this ("If you see an older
version, add Homebrew's Python to your PATH") expanded to ~60
lines of explicit guidance. Length justified by the "this can
discourage the installer" operator flag.

Operator hit two friction points walking the Mac doc on their
MacBook during the dress-rehearsal install. Both were things
the doc didn't prepare them for and both are common enough that
the next Mac installer would likely hit them too.

### Friction 1: xcode-select pointer broken

`xcode-select -p` returned "unable to get active developer
directory" even though `xcode-select` itself was present on
the system. CLT was not actually installed on disk despite
appearances. Recovery took four steps: `--reset` → check
filesystem → fall back to `softwareupdate` → verify.

Patched Step 1 of `docs/install/mac.md` with a new subsection
"If `xcode-select -p` errors with 'unable to get active
developer directory'" covering the four-step diagnostic +
recovery path (reset, check filesystem, re-point via `-s` if
files exist, `softwareupdate --list` fallback if not, manual
.dmg from Apple Developer as last resort).

### Friction 2: Homebrew post-install "Next steps" easy to miss

Operator feedback:

> "at the end of the brew install there are 3 commands listed
> as next steps that need to be executed manually from the
> CLI. the documentation needs to remind the installer not
> to overlook these. they are required to get brew to run."

The initial doc had a single parenthetical sentence about
"two echo lines + eval" that was too easy to breeze past.

Patched Step 2 with a bolded "⚠️ Do not skip the Next steps
block" callout showing the three commands literally (with
placeholder username) and explaining what breaks if they're
skipped: `brew: command not found` on every subsequent
command. Also added a recovery line (re-run the eval, confirm
~/.zprofile).

### Why both in one amendment

Both are install-flow friction discovered during the same
operator session walking the Mac doc. Grouping as one
amendment keeps the TB-US-125 historical narrative tight —
one dress-rehearsal pass surfaced these two gaps.

## Amendment (2026-12-14)

Operator feedback on the initial draft:

> "there should be a little bit more about how the user accounts
> work. administrator access is one thing, but where things are
> going to be installed and what impact does it have and where.
> there is always something about the disk space required, but
> some more up the stack should be exposed so someone like me
> who is logged in their personal account, but is little more
> than a novice with the mac os."

Mac novices need more orientation up front — what admin access
is actually used for, where things live, what their user
account owns vs what Homebrew owns, and a practical disk-usage
breakdown. Linux-first engineers also need the Mac quirks named
(launchd vs systemd, `/opt/homebrew/` vs `/usr/local/`,
`~/Library/` for app state).

Patched `docs/install/mac.md`:
- **Prerequisites** block rewritten: admin access now explains
  *what* the password prompts are for (Xcode CLT, Homebrew
  installer, possibly Ollama's first launch) and *when* they
  stop (after those three, no more sudo).
- **New "Where things land on your Mac"** section between
  Prerequisites and Step 1. Breaks down:
  - Home-directory footprint (TB project dir, `~/.ollama/`,
    launchd plist, Homebrew cache).
  - Homebrew install area (`/opt/homebrew/` on Apple Silicon,
    with note about the `/usr/local/` legacy).
  - What stays untouched (other users, system Python, /etc).
  - A disk-footprint table with realistic numbers for each
    component and a total (~13-18 GB).
- **New "macOS vs Linux: practical differences"** section
  immediately after. Names launchd vs systemd, prefix
  differences, `~/Library/` vs `~/.config/`, case-insensitive
  filesystem, GUI admin-password prompts.

Narrative order now: what works / what doesn't → prerequisites
→ where things land → macOS vs Linux → Step 1 onward. A
reader can skim the orientation if they already know Mac dev
tooling, or lean on it if they're new.

## Resolution

- **`docs/install/mac.md`** written as a short prologue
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

The WSL2 doc (`docs/install/windows-wsl2.md`, TB-US-118)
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

- **R1**: New doc `docs/install/mac.md` — short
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

- **AC1**: A reader following `docs/install/mac.md`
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
  now says "macOS: see docs/install/mac.md"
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
