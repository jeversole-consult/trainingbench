# TB-US-129: Linux install prep doc for non-Ubuntu distros

**Status**: Completed
**Created**: 2026-12-15
**Completed**: 2026-12-15 (initial); 2026-12-18 (removal amendment)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-18): doc removed

The doc shipped by this story was deleted per **TB-US-132**.
Reason: the Fedora/RHEL, Arch, and openSUSE sections were
authored from package-registry lookups, not empirical installs.
The operator flagged shipping unverified content during Linux
Track A dress-rehearsal prep.

What remained of the Linux coverage after removal:
- Ubuntu 24.04 — INSTALL.md (primary walkthrough)
- Debian — same INSTALL.md (identical package names + apt syntax)
- Fedora / Arch / openSUSE — not yet validated; a Supported-
  environment note in INSTALL.md names the status honestly.

This story (TB-US-129) stays Completed per "stories are
permanent." The amendment records that the output was later
walked back. Future distro-specific validation would be new
stories, not a revival of this one.

## Resolution

- **`docs/install/linux.md`** written. Structure: framing
  block (Ubuntu users skip this doc) → "which distros does
  this cover" family table → per-family Step 1 commands
  (Fedora/RHEL `dnf`, Arch `pacman`, openSUSE `zypper`,
  non-Ubuntu Debian `apt`) → NVIDIA driver pointers per
  distro for Track A users → hand-off to INSTALL.md Step 2
  onward → distro-specific notes section → troubleshooting
  table for Linux-specific gotchas.
- **INSTALL.md Supported-environment OS bullet** updated:
  now explicitly names the Ubuntu 24.04 primary focus and
  points non-Ubuntu Linux users at the new prep doc,
  alongside the existing WSL2 and Mac pointers.

### AC verification
- **AC1**: A reader on Fedora, Arch, openSUSE, or
  non-Ubuntu Debian has a distro-specific prereq command
  that maps to Ubuntu's `apt install` line.
- **AC2**: Opening paragraph explicitly directs Ubuntu
  users to INSTALL.md.
- **AC3**: Each distro section covers Python 3 + pip +
  venv + git + tesseract + poppler + build toolchain +
  zstd. Verified against the INSTALL.md Step 1 list.
- **AC4**: INSTALL.md's OS bullet rewritten; new doc
  linked.
- **AC5**: Scrub pre-flight to be run before commit.

**Source**: Operator plan noted during TB-US-127 reorg
(2026-12-15):

> "will be adding the linux install soon."

TB-US-127's Design notes anticipated this: "future
Linux-flavored install docs can join `docs/install/` as
siblings (e.g., Fedora, Arch)." This story files the
first one.

## Story

As a Linux user on something other than Ubuntu 24.04 — the
single distro INSTALL.md walks through end-to-end — I need
a short prep guide that gives me my distro's equivalent for
Step 1's `apt install` block, then points me at INSTALL.md
Step 2 onward. The rest of the install (Ollama, clone,
venv, configure, start, verify) is distro-neutral once the
system prereqs are in place.

## Background

INSTALL.md is Ubuntu-focused (explicitly tested on Ubuntu
24.04 LTS). A reader on Fedora, Arch, openSUSE, or
non-Ubuntu Debian hits the `sudo apt install ...` command
at Step 1 and stalls — they have to translate to their
distro's package manager on their own and guess at any
package-name differences.

The install prologue pattern established by TB-US-118
(WSL2) and TB-US-125 (Mac) solves the same problem for
those platforms. Linux-non-Ubuntu users deserve the same
treatment.

### Package name translation

TB's Step 1 dependencies and their likely names across
major distros:

| Role | Ubuntu | Fedora/RHEL | Arch | openSUSE |
|---|---|---|---|---|
| Python 3.x | `python3 python3-pip python3-venv` | `python3 python3-pip` (venv built-in) | `python python-pip` (venv built-in) | `python3 python3-pip python3-virtualenv` |
| Version control | `git` | `git` | `git` | `git` |
| OCR fallback | `tesseract-ocr` | `tesseract` | `tesseract` | `tesseract-ocr` |
| PDF utilities | `poppler-utils` | `poppler-utils` | `poppler` | `poppler-tools` |
| Build toolchain | `build-essential` | `gcc make` (or `@development-tools`) | `base-devel` | `patterns-devel-base-devel_basis` |
| zstd (Ollama) | `zstd` | `zstd` | `zstd` | `zstd` |

Package names verified against current distro package
registries as of 2026-12. Minor variation within distro
families (e.g., CentOS Stream vs RHEL) is expected but
covered by the dnf/yum mapping.

## Scope

- **R1**: New doc `docs/install/linux.md` — prologue for
  non-Ubuntu Linux distros.
- **R2**: Content:
  - Framing block: "Ubuntu 24.04? use INSTALL.md
    directly. Other Linux? this doc replaces Step 1."
  - Distro-specific prereq install commands for Fedora/RHEL,
    Arch, openSUSE, and non-Ubuntu Debian.
  - Note on Ollama install: the `curl … | sh` script works
    across distros (the zstd note from TB-US-110 stays
    inline in the prereq commands).
  - Note on NVIDIA driver: distro-specific, with pointers.
  - Hand-off to INSTALL.md Step 2 (Install Ollama).
- **R3**: Update INSTALL.md's Supported-environment OS
  bullet to mention the new doc for non-Ubuntu Linux
  users.
- **R4**: Doc-only; no version bump per TB-US-122. Scrub
  pre-flight stays clean.

## Acceptance criteria

- **AC1**: A reader on Fedora, Arch, openSUSE, or
  non-Ubuntu Debian can read `docs/install/linux.md`,
  run the distro-equivalent prereq command, and reach
  INSTALL.md Step 2 without friction.
- **AC2**: The doc is explicit that Ubuntu 24.04 users
  skip it entirely and use INSTALL.md.
- **AC3**: Each distro section cites the package names
  for the same six roles INSTALL.md Step 1 covers (python,
  venv, pip, git, tesseract, poppler, build toolchain,
  zstd).
- **AC4**: INSTALL.md's Supported-environment OS bullet
  references the new doc for non-Ubuntu Linux users.
- **AC5**: Scrub pre-flight clean.

## Not in scope

- Testing the install on each distro. The doc is based
  on package-registry lookups, not empirical validation.
  A "verified on <distro>" line can be added as individual
  installs validate it.
- Container-specific flavors (Docker, Podman, nixpkgs
  derivation). Those are separate stories if demand
  arises.
- Distro-specific NVIDIA driver walkthrough. Each distro
  has its own driver story (RPM Fusion for Fedora, AUR
  packages for Arch, etc.) — doc points at distro
  documentation rather than duplicating.
- Minor distro variants like Rocky Linux, AlmaLinux, Linux
  Mint, Pop!_OS. These share a parent (RHEL or Ubuntu
  respectively); doc notes the family mapping.

## Design notes

### Why not fold into INSTALL.md

Keeping INSTALL.md linear (Ubuntu-focused, one path from
Step 1 to Step 7) is a readability win for the majority
case. Adding distro conditionals inline would clutter
every step. A separate prologue absorbs the complexity
for the minority case and keeps the main walkthrough
clean. Same pattern TB-US-118 and TB-US-125 established.

### Why not test on each distro before publishing

Pre-launch, the operator has one Linux test environment
(Ubuntu 24.04 WSL2 and native). Testing Fedora/Arch/
openSUSE would require spinning up VMs that aren't on
the critical path. The doc ships based on package-manager
docs and gets `verified on <distro>` annotations as users
report back.

### Why "linux.md," not "linux-non-ubuntu.md"

Consistency with mac.md and windows-wsl2.md — platform-
level filenames. The doc's opening paragraph is explicit
that Ubuntu users skip it. Filename purity matters less
than content clarity.

## Related

- Pattern-mates: TB-US-118 (WSL2 prologue), TB-US-125
  (Mac prologue). Same structure.
- Composes with TB-US-127 / TB-US-128 docs reorg —
  this is the first new sibling under `docs/install/`
  after the restructure.
