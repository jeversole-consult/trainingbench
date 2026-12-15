# TB-US-117: Promote Ollama install to its own numbered step in INSTALL.md

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

INSTALL.md restructured so the manual walkthrough runs
top-to-bottom without subsection detours:

- **New Step 2: Install Ollama** inserted after Step 1
  (system binaries). Includes the install command, model
  pull, and a reachability verification via
  `curl http://localhost:11434/api/tags`. Framed as
  universal first-run prereq (not Tier B-only) with a
  skip-if note for OpenAI / pre-trained adapter users.
- **Renumbering**: Step 2 (Clone) → 3, Step 3 (venv) → 4
  (sub-steps 3a/3b → 4a/4b), Step 4 (Configure) → 5,
  Step 5 (Start) → 6, Step 6 (Verify) → 7.
- **Step 5's "About the LLM backend choice"** stripped of
  the Ollama install commands. Reframed as a concise
  `peft` / `ollama` / `openai` comparison pointing at
  Step 2 for the install.
- **Troubleshooting cross-ref** updated: "See Step 3a"
  → "See Step 4a" for the torch cu128 recovery row.

### AC verification
- **AC1**: Steps 1–7 run linearly; the only shell commands
  are inside numbered steps, not subsections.
- **AC2**: `grep -nE "^## Step [0-9]:" INSTALL.md` emits
  7 headers in order (verified: lines 108, 157, 192, 208,
  262, 314, 380).
- **AC3**: Step 2 explicitly notes Ollama is for both
  tiers, skippable only with OpenAI or pre-trained
  adapter.
- **AC4**: `grep "Step 3a" INSTALL.md` returns zero
  matches.
- **AC5**: Step 5's LLM-backend subsection contains no
  `curl -fsSL https://ollama` or `ollama pull` lines.

### Supersedes

TB-US-110's Ollama placement decision is walked back
here. TB-US-110's substantive content (zstd in Step 1,
Ollama mentioned in INSTALL.md) remains intact; this
story just moves where the install commands physically
live.

**Source**: Operator feedback 2026-12-08 after the step 1a
execution:

> "there was a step where i had to manually install ollama
> due to the dependency. it seemed to be outside the flow
> of a stepwise install. i was going through this with
> claude code and i had to cut and paste commands from this
> window into the WSL2 window"

## Story

As a first-time TrainingBench operator following the manual
install walkthrough, I want Ollama installation to be its
own numbered step in the stepwise sequence — not buried
inside Step 4's "About the LLM backend choice" subsection —
so I don't have to improvise when I reach it.

## Background

TB-US-110 added `zstd` to the Step 1 apt-install list and
mentioned Ollama's installer in a subsection of Step 4
("Configure the environment"). That left the Ollama install
command (`curl -fsSL https://ollama.com/install.sh | sh` +
`ollama pull llama3.1:8b`) parked inside a configuration
step, between env-var setup and backend startup.

On a real walkthrough (step 1a on JEC-NUC-1 WSL2), the
operator couldn't just walk down the numbered steps — they
had to detour into a sub-section, cut-paste commands from a
separate window, then return to Step 5.

Clarification during the design question: Ollama is **not**
Tier-B-only. A fresh Tier-A install also has no trained
adapter yet, so first-run chat still needs Ollama (or an
OpenAI key). Effectively universal first-chat prerequisite.

## Scope

- **R1**: Insert a new **Step 2: Install Ollama** between
  the current Step 1 (system binaries) and the current
  Step 2 (clone). Include:
  - One-line explanation that Ollama is the default
    first-chat LLM backend, skippable only with OpenAI
    key or pre-trained adapter.
  - The install command (`curl … | sh`) with a note that
    zstd is already in Step 1's apt list.
  - The model pull (`ollama pull llama3.1:8b`).
- **R2**: Renumber subsequent steps:
  - Step 2 "Clone" → Step 3
  - Step 3 "venv" → Step 4 (sub-steps 3a → 4a, 3b → 4b)
  - Step 4 "Configure" → Step 5
  - Step 5 "Start backend" → Step 6
  - Step 6 "Verify" → Step 7
- **R3**: Strip the Ollama install commands from the
  "About the LLM backend choice" subsection of the
  renumbered Step 5. The prose about choosing between
  peft / ollama / openai stays; the install commands move
  to Step 2.
- **R4**: Update the one internal cross-reference "See
  Step 3a" (troubleshooting row for torch cu130/cu128) to
  "See Step 4a".

## Acceptance criteria

- **AC1**: A reader following INSTALL.md linearly from
  Step 1 through Step 7 never has to jump to a subsection
  to run a shell command.
- **AC2**: `grep -nE "^## Step [0-9]:" INSTALL.md` emits
  seven step headers (Steps 1-7) in order.
- **AC3**: Step 2 explicitly states Ollama is for both
  tiers, not Tier B only.
- **AC4**: No orphan references to "Step 3a" remain.
  `grep "Step 3a" INSTALL.md` returns zero matches.
- **AC5**: Step 5's LLM-backend subsection no longer
  contains `curl -fsSL https://ollama.com/install.sh` or
  `ollama pull llama3.1:8b`.

## Not in scope

- Updating `docs/pages/install.md` or
  `docs/pages/getting-started.md`. Secondary doc surfaces
  — defer to a sweep story when the operator is ready.
- Changes to `./install.sh` script. The script's prompt
  flow is unchanged; this is purely a doc restructure.
- Introducing a tier-detection step. Readers still
  self-identify as Tier A / Tier B based on their
  hardware; the new Step 2 just notes OpenAI /
  pre-adapter users can skip.

## Design notes

### Why not "Tier B only"

A first-time Tier A operator has a GPU but no trained
adapter yet. Chat needs an LLM backend on day one.
Options are (a) OpenAI (needs key), (b) PEFT (needs
adapter you don't have), or (c) Ollama. Ollama is the
free/local default for any fresh install, independent of
GPU presence.

### Why a step, not a subsection

The entire "manual walkthrough" promise of INSTALL.md is
that an operator can run top-to-bottom without improvising.
Subsections inside configuration steps break that promise
the first time an operator reaches one that needs shell
commands rather than config edits.

## Related

- Supersedes the TB-US-110 placement decision for the
  Ollama install snippet. TB-US-110's substantive
  content (zstd in Step 1, Ollama install mentioned)
  remains; this story just moves where the install
  commands live.
- Operator feedback source: 2026-12-08 conversation,
  pre-clean-test on JEC-NUC-1 WSL2.
