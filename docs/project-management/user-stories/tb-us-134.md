# TB-US-134: Document local-vs-global install footprint in INSTALL.md

**Status**: Completed
**Created**: 2026-12-18
**Completed**: 2026-12-18 (initial); 2026-12-18 (Linux Ollama location correction)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-18): Linux Ollama is system-wide, not user-scoped

Initial doc put Ollama models under `~/.ollama/models/` for all
platforms, framed as "global to your user." Operator cross-
checked against the actual homelabAI setup:

- Binary: `/usr/local/bin/ollama` (system path)
- Service: `/etc/systemd/system/ollama.service`, enabled,
  running as the `ollama` system user
- Models: `/usr/share/ollama/.ollama/models/`, owned by
  `ollama:ollama`
- `~/.ollama/models/` under the operator's user doesn't exist

The standard Linux installer (`curl -fsSL
https://ollama.com/install.sh | sh`) always produces this
system-wide layout. The Mac installer (`brew install ollama` +
`brew services start ollama`) produces user-scoped models
because brew services run under a launchd user agent. So:

- **Linux standard installer** → Ollama is global to the OS;
  models shared across ALL users.
- **Mac Homebrew installer** → Ollama is user-scoped; models
  shared across TB installs for that user.

INSTALL.md's "Install footprint" section rewritten to split
these cases:
- "Global to your user" bucket now mentions Mac Ollama models
  with a pointer to the Linux case below.
- "Global to the machine" bucket now includes Linux Ollama
  models at `/usr/share/ollama/.ollama/models/` and the
  running-user story (`ollama` system user).
- "Implications" cleanup command updated to `ollama rm
  llama3.1:8b` (works on either platform) rather than
  path-specific removal.

### Why this matters

The partition shape — three buckets (local, user, machine) —
stays the same. But where Ollama sits in that partition flips
by platform. Readers on Linux following the initial doc might
have expected a per-user Ollama they could nuke by removing
their home directory; actual uninstall needs the system-level
`/usr/share/ollama/` path (or the platform-neutral `ollama rm`
command).

**Source**: Operator question 2026-12-18 while preparing the
Linux Track A install:

> "does this model download into the local directory for the
> project llama3.1:8b? what is local to the project and what is
> global? we need to identify that divide and document it."

## Story

As an operator about to run a TB install, I want to understand
the local-vs-global partition up front — what grows inside the
project directory, what lives in user caches, and what's
system-wide. This matters for:
- Disk planning (which disk the model lives on vs the project)
- Multi-install scenarios (second TB install re-uses the Ollama
  model + HF cache automatically)
- Clean-up (deleting the project dir doesn't reclaim the model
  caches)
- Headless-server GPU workflows (training models may be
  gigabytes under `~/.cache/`)

## Background

The Mac doc's "Where things land on your Mac" section covered
this partition platform-specifically. INSTALL.md's overview-and-
router role had no cross-platform statement on the partition —
readers only learned about it if they clicked through to the
Mac prep doc. Readers on Linux got no equivalent heads-up.

Not a bug in the Mac doc; a gap in INSTALL.md's overview role.

## Scope

- **R1**: Add a new section "Install footprint: local vs
  shared" to `INSTALL.md` immediately after "What the install
  looks like" and before "Headless-server access." Position
  matters — reader orients on shape before picking a platform.
- **R2**: Content: three buckets (local to project, global to
  user, global to machine), each with the concrete paths and a
  note about what's in it. Short implications section
  (second-install re-use, clean-uninstall needs model-cache
  removal).
- **R3**: Cross-reference the existing Mac doc section for
  Mac-specific paths; defer to it rather than duplicating.
- **R4**: Doc-only; no version bump per TB-US-122. Scrub
  pre-flight clean.

## Acceptance criteria

- **AC1**: `INSTALL.md` has a new "Install footprint: local vs
  shared" section between "What the install looks like" and
  "Headless-server access."
- **AC2**: Section covers three buckets: local-to-project,
  global-to-user, global-to-machine.
- **AC3**: Each bucket lists concrete paths and representative
  contents (venv, users.db, etc. for local; Ollama model, HF
  cache for user-global; Ollama binary, apt packages for
  machine-global).
- **AC4**: "Implications" subsection names the re-use case
  (second install), the clean-uninstall case (model caches
  survive), and the headless-server case (training models
  under `~/.cache/`).
- **AC5**: Mac-specific details stay in `docs/install/mac.md`;
  INSTALL.md section cross-references rather than duplicates.
- **AC6**: Scrub pre-flight clean.

## Not in scope

- Platform-specific path variants in INSTALL.md (Mac vs
  Linux). Platform-specific detail stays in the platform
  walkthrough.
- Managing/pruning model caches. The doc describes what
  exists; cache pruning commands (e.g., `ollama rm`,
  `huggingface-cli delete-cache`) are a separate reference
  if the operator wants them later.
- A dedicated `docs/` doc for footprint. The section is
  short enough to fit in INSTALL.md's overview role; splitting
  it out would add a hop without saving much space.

## Design notes

### Why in INSTALL.md, not a sibling doc

INSTALL.md is the overview+router. Readers who care about
"what shape is this install" need the answer there, before
they click into their platform's walkthrough. A sibling doc
would move the answer one click further from where the
question arises.

### Why three buckets, not four

Local-to-project, global-to-user, global-to-machine covers
everything TB touches. A fourth "global to all tenants" level
would only matter for a hosted-service scenario TB doesn't
target yet.

## Related

- Pattern-mate: Mac doc's "Where things land on your Mac" —
  this story generalizes that shape to all platforms.
- Operator source: 2026-12-18, prepping Linux Track A test.
