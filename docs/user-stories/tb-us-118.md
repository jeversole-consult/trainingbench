# TB-US-118: Windows + WSL2 install prep doc (launch-phase shaped)

**Status**: Completed
**Created**: 2026-12-10
**Completed**: 2026-12-10 (initial); 2026-12-13 (host-bind correction)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-13)

Initial WSL2 doc stated `--host 0.0.0.0` is "required" and
that `127.0.0.1` would be unreachable from the Windows
browser. Operator correction during clean-test restart:

> "the last time i restarted i used this line
> venv/bin/python -m uvicorn backend.api.main:app --host
> 127.0.0.1 --port 8005"

Modern WSL2 (Windows 11 with mirrored-mode networking)
shares the loopback between the distro and the host, so
`127.0.0.1` IS reachable from the Windows browser via
`http://localhost:8005`. The `install.sh` completion
message already recommends `127.0.0.1`.

Patched `docs/install-on-windows-wsl2.md`:
- WSL2-specific notes section now names `127.0.0.1` as
  the recommended bind (loopback-only, safer) and
  `0.0.0.0` as a fallback for older WSL2 or non-mirrored
  installs.
- Troubleshooting-table row for "Windows browser can't
  reach localhost" now describes the older-WSL2 /
  non-mirrored scenario rather than implying every
  WSL2 install needs 0.0.0.0.

## Resolution

- **`docs/install-on-windows-wsl2.md`** written as a short
  prologue to INSTALL.md. Covers: WSL2 install on
  Windows (admin PowerShell `wsl --install`), Ubuntu
  user + project directory, optional network
  sanity check, hand-off to INSTALL.md Steps 1-7.
  WSL2-specific callouts: `--host 0.0.0.0`,
  WSL2-filesystem-vs-`/mnt/c` performance, two-terminal
  workflow, GPU passthrough note for Track A users.
  Launch-phase shape — HTTPS clone to
  `eversole-learning/trainingbench`, no SSH mention.
- **`INSTALL.md` "Supported environment"** updated:
  OS bullet now points Windows users at the new WSL2
  doc; "not tested" list no longer blanket-rejects
  Windows (just non-WSL2 Windows).
- **`projmgmt/docs/launch-readiness/test-phase-operator-notes.md`**
  (operator-local, not shipped) captures the two
  test-phase deltas: SSH-key setup and the
  `jeversole-consult` clone URL. Includes the full
  test-phase command sequence end-to-end for
  re-executing the clean test without re-deriving
  the SSH detour.

### AC verification
- **AC1**: `docs/install-on-windows-wsl2.md` Steps 1-3
  take a Windows user from stock Windows to a WSL2
  shell in a project dir; Step 4 hands off to
  INSTALL.md. No improvisation required.
- **AC2**: `grep -i "ssh\|jeversole-consult" docs/install-on-windows-wsl2.md`
  returns zero matches. Only `eversole-learning`
  clone URL appears.
- **AC3**: INSTALL.md's Supported-environment OS bullet
  now contains the one-line Windows-WSL2 callout.
- **AC4**: WSL2 doc's "WSL2-specific notes" section
  flags `--host 0.0.0.0` with an explicit
  "Windows browser cannot reach otherwise" reason.
- **AC5**: `projmgmt/docs/launch-readiness/test-phase-operator-notes.md`
  exists with both deltas captured.

**Source**: Operator walkthrough on 2026-12-10 after the
step 1a clean-test findings:

> "ok let me get the sequence straight. for windows i first
> install an ubuntu VM manually. this is a necessary
> pre-step. this setup involves creating a user id say
> /home/<username>. under that directory i create a new
> directory where i want the install to land. walk me
> through what happens after that. this all needs to be
> captured in detail"

Follow-up clarification:

> "currently i am using github SSH keys because we are
> using a private repo to test. when i publish it will
> then be available to the public under eversole-learning
> and should not require SSH keys"

## Story

As a Windows user wanting to install TrainingBench, I need
a launch-phase-shaped prep guide that gets me from a
stock Windows machine to a WSL2 Ubuntu shell sitting in
a project directory — at which point the existing
INSTALL.md walkthrough takes over. The guide should
assume the repo is public under `eversole-learning` (no
SSH keys required), not the test-phase `jeversole-consult`
private repo.

## Background

INSTALL.md currently starts at "Step 1: Install system
binaries" and assumes:
- The reader is on a Linux shell
- A project directory exists
- The reader can `git clone` (implicitly: via HTTPS for
  public repos, or SSH for private)

Windows users via WSL2 have three WSL2-specific prep
items before they reach INSTALL.md Step 1:

1. Install WSL2 + Ubuntu on Windows
2. Create a Linux user + project directory
3. (Optional) Verify WSL2 → Windows networking before
   downloading a 5 GB model

The current doc set doesn't cover these. The step 1a
execution (JEC-NUC-1) hit each of them.

A secondary observation: the same walkthrough, done
from the test-phase `jeversole-consult` private repo,
requires an SSH key setup step the launch-phase
walkthrough won't need. That delta is a test-phase
operator concern, not a shipped-doc concern.

## Scope

- **R1**: New doc `docs/install-on-windows-wsl2.md`
  covering WSL2-specific prep. Launch-phase shape —
  HTTPS clone, public repo, no SSH prerequisite.
- **R2**: Doc structure as a **prologue** to INSTALL.md,
  not a parallel install walkthrough. Points at
  INSTALL.md for Steps 1-7 (the parts that are
  platform-identical).
- **R3**: WSL2-specific callouts the doc owns:
  - How to install WSL2 + Ubuntu on Windows
  - How to pick a Linux user + project directory
  - Optional network-reachability sanity check
  - `--host 0.0.0.0` on uvicorn (required for Windows
    browser access)
  - Keep the install inside the WSL2 filesystem, not on
    `/mnt/c/...`
- **R4**: Link from INSTALL.md's "Supported environment"
  section to the new doc, so Windows users discover it.
- **R5**: Capture the test-phase SSH-key + private-repo
  deltas in a short operator notes file at
  `projmgmt/docs/launch-readiness/test-phase-operator-notes.md`.
  Operator-local, not shipped with TB.

## Acceptance criteria

- **AC1**: A Windows user can go from a stock Windows
  machine through `docs/install-on-windows-wsl2.md`'s
  Steps 1-3, land in a WSL2 Ubuntu shell inside
  `~/<project-dir>`, then follow INSTALL.md linearly
  without additional improvisation.
- **AC2**: The new doc never mentions SSH keys or
  private-repo clone URLs. HTTPS clone to
  `eversole-learning/trainingbench` is the only clone
  path shown.
- **AC3**: INSTALL.md's "Supported environment" section
  has a one-line callout pointing Windows users at the
  new doc.
- **AC4**: The WSL2 doc flags `--host 0.0.0.0` as
  required for Windows-browser access, with a sentence
  of why.
- **AC5**: `projmgmt/docs/launch-readiness/test-phase-operator-notes.md`
  exists and captures the two test-phase deltas (SSH key
  + private-repo URL).

## Not in scope

- A macOS install prep doc. Separate story if the
  operator wants to target Mac users.
- Enabling WSL2 on Windows via Group Policy or
  corporate-managed machines. Covers consumer/home
  install path only.
- Documenting WSL1 → WSL2 migration. Assumes a fresh
  WSL2 install.
- Updating `docs/pages/*` site content (that's a sweep
  for a later story).
- Automating WSL2 setup from inside `./install.sh`
  (cross-OS-boundary bootstrap not in scope).

## Design notes

### Why a prologue, not a parallel walkthrough

INSTALL.md Steps 1-7 are platform-identical from Ubuntu
Linux's perspective. WSL2 Ubuntu is Ubuntu. Duplicating
the content would create drift risk. Better: a short
Windows-WSL2 prep doc that hands off to INSTALL.md.

### Why the operator notes file

The test-phase SSH-key + `jeversole-consult` clone URL
are launch-readiness scaffolding that disappears at
publish. They don't belong in shipped docs. But they
*do* belong in an operator-local reference so re-running
the clean test doesn't require re-deriving the SSH detour.

## Related

- Operator feedback source: 2026-12-10 conversation,
  mid-clean-test on JEC-NUC-1 WSL2.
- Composes with TB-US-117 (Ollama as Step 2) and
  TB-US-109/110 (README prereqs + zstd) as the
  pre-launch install-UX trio.
