# TB-US-110: INSTALL.md should mention `zstd` as Ollama install prereq

**Status**: Backlog (drafted; not yet in flight)
**Created**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-07 zstd entry).

## Story

As a new TB user installing Ollama as part of a Tier B
(CPU-only) TB setup, I want to know I need the `zstd`
system package BEFORE I run Ollama's installer, so that
Ollama's installer doesn't fail with a `zstd` extraction
error mid-flow.

## Background

Step 1a execution on 2026-12-07 revealed: Ollama's official
install script (`curl -fsSL https://ollama.com/install.sh | sh`)
uses zstd-compressed archives. On stock Ubuntu 24.04 WSL2,
`zstd` is not installed by default. The installer aborts with:

```
ERROR: This version requires zstd for extraction. Please install zstd and try again:
  - Debian/Ubuntu: sudo apt-get install zstd
```

Easy fix: `sudo apt-get install -y zstd`. But TB's INSTALL.md
doesn't mention this as part of the Tier B / Ollama setup
path.

## Scope

- **R1**: Add `zstd` to the system-prereq list in INSTALL.md
  Step 1 — either as always-install, or as a conditional
  "if you plan to use Ollama" entry.
- **R2**: In the Ollama-setup section of INSTALL.md (if
  there is one; if not, add a brief Ollama-prereqs
  subsection), mention zstd explicitly with the apt command.

## Acceptance criteria

- **AC1**: A user following INSTALL.md to install Ollama
  for Tier B does not hit the "requires zstd" error.
- **AC2**: zstd is listed somewhere in INSTALL.md's prereq
  section with the apt / brew / equivalent install commands
  per OS.

## Not in scope

- Changes to `./install.sh` behavior. TB's installer does
  not currently gate on Ollama being installed; that's a
  separate decision. (The installer does warn if the
  Ollama base URL is unreachable, but doesn't install
  Ollama for the user.)
- Automatic Ollama install from within `./install.sh`. That
  would be a larger scope change and should be a separate
  story.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-07 zstd entry)
- Composes with TB-US-109 (README quick-start prereqs)
