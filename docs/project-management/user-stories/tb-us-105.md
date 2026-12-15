# TB-US-105: Stop shipping GSM8K-derived JSONL files; operators regenerate locally

**Status**: Completed
**Created**: 2026-11-25
**Completed**: 2026-11-26
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

## Story

As the TrainingBench maintainer preparing for public launch,
I want the 8 GSM8K-derived JSONL files currently tracked in
the repo to be **untracked** — kept locally on the operator's
workstation when generated, but never shipped with TB — so
that TB's public distribution contains only TB-authored
source code and no third-party dataset content, even in
derivative form.

Operators who want the math-example demo run
`scripts/download_gsm8k.py` + `scripts/prep_math_example_jsonl.py`
locally, which produces the same JSONL files from the MIT-
licensed GSM8K source they fetch themselves.

## Background

Pre-launch audit 1a.2 and 1a.3 established:

- 6 training-set JSONL files in `training-sets/` and 2
  eval-set JSONL files in `backend/harnesses/data/` are
  currently git-tracked derivatives of GSM8K content
  (Cobbe et al., 2021).
- TB-authored prep scripts (`prep_math_example_jsonl.py`,
  `prep_math_failures_jsonl.py`, `prep_math_v5` through
  `v8`, `prep_math_holdout_jsonl.py`) deterministically
  reproduce these files from a local GSM8K download.
- Operator framing (2026-11-26): "GSM8K is just an example
  of one configuration that was used to explore how to use
  TB." The math-example walkthrough is pedagogical, not
  canonical. TB is LLM-agnostic and dataset-agnostic.

Under this framing, shipping GSM8K-derived JSONL files
isn't necessary. The scripts that produce them are
TB-authored and ship normally. The dataset source stays
where it lives (HuggingFace, operator downloads).

**Benefit**: TB's distribution contains zero third-party-
derived content. The ATTRIBUTIONS surface becomes tiny
("GSM8K is referenced by prep scripts; operator downloads
it under its MIT license") rather than "these 8 files in
the repo contain reformatted upstream content."

## Scope

### Code changes

- R1: Remove the 6 files from `training-sets/` from git
  tracking via `git rm --cached` + add to `.gitignore`.
  Files stay on local operator workstations where they
  exist today.
- R2: Remove the 2 files from `backend/harnesses/data/`
  from git tracking the same way. Files stay local.
- R3: Update `backend/api/first_run_seeder.py` — when
  `TRAINING_SET_PATH` or `EVAL_DATASET_PATH` is missing,
  the seeder already skips gracefully. Improve the
  error message to point operators at the prep scripts:
  "math-example training/eval files missing. Run
  `scripts/download_gsm8k.py && scripts/prep_math_example_jsonl.py`
  to generate them locally."
- R4: `.gitignore` additions for the untracked paths
  (so they don't reappear via `git add .`).

### Prep-script clarifications

- R5: `scripts/prep_math_example_jsonl.py` — add a header
  comment making it clear the OUTPUT files are intentionally
  not committed; operator runs this script to produce them
  locally. The downstream prep scripts (v5/v6/v7/v8,
  failures, holdout) inherit the same stance via their
  existing docstrings.

### Docs

- R6: Create `ATTRIBUTIONS.md` at the TB repo root. Brief —
  one section on GSM8K, acknowledges the prep scripts
  reference it, confirms TB does not ship or redistribute
  it, points to the operator-runs-locally workflow.
- R7: Link `ATTRIBUTIONS.md` from `README.md` under
  Documentation.
- R8: Update `INSTALL.md` math-example quickstart (if any)
  to include the two script-runs as a prereq step.
- R9: `rag-seeds/math-example-v1/LICENSES.md` stays
  unchanged — it correctly attributes the rag-seeds as
  original EL authorship. ATTRIBUTIONS.md doesn't duplicate
  it.

## Acceptance criteria

- AC1: `git ls-files training-sets/` returns empty (6 files
  no longer tracked).
- AC2: `git ls-files backend/harnesses/data/` returns empty
  (2 files no longer tracked).
- AC3: `.gitignore` covers both paths; `git check-ignore`
  verifies.
- AC4: Local operator workstation still has the files on
  disk (no destructive removal — operator runs today).
- AC5: Fresh clone of TB after this change has no GSM8K-
  derived content in the working tree.
- AC6: After running
  `scripts/download_gsm8k.py && scripts/prep_math_example_jsonl.py`
  on a fresh clone, the 2 primary files reappear on disk
  (v1 + math_eval_200), and the first-run seeder succeeds.
- AC7: `ATTRIBUTIONS.md` exists at repo root, is short,
  names GSM8K/Cobbe/MIT, and does NOT mention any LLM
  provider or customer-specific terms.
- AC8: README.md links to `ATTRIBUTIONS.md`.

## Not in scope

- Rewriting git history to remove the previously-committed
  JSONL files from past commits. (The contents will still
  be visible via `git show <old-commit>:training-sets/...`
  until a history rewrite happens.) **History-rewrite
  decision deferred**: if legal/branding review later wants
  the content purged from past commits too, that's a
  separate story using `git filter-repo`.
- Changes to the v2/v5/v6/v7/v8 prep scripts (they already
  work; they produce derivative variants that don't need to
  ship either).
- Attribution for LLM providers (Llama, OpenAI, Anthropic,
  etc.) — explicitly out of scope per operator framing: TB
  is LLM-agnostic.

## Design notes

### Why untrack-plus-gitignore rather than untrack-plus-delete-locally

Operator's local workstation currently has these files and
uses them actively. Removing them locally would break ongoing
work (first_run_seeder, scripts, running demos) until the
operator regenerates them. Untracking-only preserves the
current working state while closing the public-distribution
leak.

### Why not just add ATTRIBUTIONS.md and keep the files tracked

That was the original plan (Option A in the prior
discussion). Option B — untrack entirely — is tighter:
nothing third-party-derived ships, period. Attribution
surface shrinks. Legal/branding review surface shrinks.
Future operators don't inherit a "which parts came from
GSM8K?" question.

### Why the first-run seeder gracefully skips rather than auto-runs

Auto-running `download_gsm8k.py` at first start would:
- Make the first-boot experience quietly slow (large
  download)
- Require HuggingFace access at the moment of first start
- Assume the operator wants the math-example demo

A graceful skip with clear instructions matches TB's
"operator decides what to run" philosophy. If the operator
wants the demo, they run the two scripts and restart.
