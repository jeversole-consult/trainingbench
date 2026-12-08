# TB-US-109: README quick-start should reference INSTALL.md Step 1 prereqs

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

README.md Install section now includes an Ubuntu/Debian
apt-install line BEFORE the `./install.sh` invocation with
an inline hint to INSTALL.md Step 1 for other OSes. The
existing full-walkthrough callout to INSTALL.md remains
below for the additional prereqs (OCR, PDF, build-essential,
zstd, etc.).

### AC verification
- **AC1**: On a stock Ubuntu 24.04 install, following the
  README quick-start verbatim installs the minimum prereqs
  (python3, python3-venv, python3-pip, git) before invoking
  `./install.sh`. No "pip3 not found" abort.
- **AC2**: python3, python3-venv, python3-pip, git are
  embedded in README. Additional prereqs are in INSTALL.md
  Step 1 and reached via the explicit link.
- **AC3**: Non-Ubuntu users hit the inline "other OSes:
  see INSTALL.md Step 1" pointer before running
  `./install.sh`.

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-07 python3-pip entry).

## Story

As a new TrainingBench user following the README quick-start,
I want to know I need to install `python3-pip` and
`python3-venv` as system packages BEFORE running `./install.sh`,
so that `./install.sh` doesn't abort at the prereq-check step
confusing me with my first interaction with the product.

## Background

Step 1a execution on 2026-12-07 revealed: on a stock Ubuntu
24.04 WSL2 install, `python3` is present by default but
`python3-pip` and `python3-venv` are NOT. When a user follows
the README's quick-start:

```
git clone <url>
cd trainingbench
./install.sh
```

`./install.sh` correctly bails at the prereq check with an
actionable "On Ubuntu: sudo apt install python3-pip" error.
The installer is doing the right thing. But the user's
experience is: "clean install procedure that fails on the
first command." That's bad first impression.

INSTALL.md Step 1 lists these packages. The quick-start in
README.md skips that step by design (it's a quick-start).
Operators who skip reading INSTALL.md hit this.

## Scope

- **R1**: Update `README.md` Install section to either:
  - (a) Include a single-line apt-install command before the
    `./install.sh` invocation, OR
  - (b) Add an explicit "install system prerequisites (see
    INSTALL.md Step 1)" callout before `./install.sh`
- **R2**: Operator decides (a) vs (b). My lean: (a) for
  Ubuntu/Debian happy path — gets most users through without
  reading INSTALL.md — with (b)-style callout for other OSes.

## Acceptance criteria

- **AC1**: A user following README's updated quick-start
  verbatim, on a stock Ubuntu 24.04 install, does not hit the
  "pip3 not found" error.
- **AC2**: The prereq list (python3-pip, python3-venv, git,
  curl, optionally tesseract-ocr + poppler-utils) is either
  embedded in the README or explicitly linked from there.
- **AC3**: Non-Ubuntu users are routed to INSTALL.md for
  distro-specific equivalents.

## Not in scope

- `install.sh` behavior changes (its prereq-check already
  works correctly).
- INSTALL.md itself — Step 1 already correctly lists these
  packages.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-07 python3-pip entry)
- Composes with TB-US-110 (INSTALL.md Ollama-prereq additions)
