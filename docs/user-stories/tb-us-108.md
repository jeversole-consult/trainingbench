# TB-US-108: `scripts/publish-redacted.sh` — produce a redacted-history branch ready for public push

**Status**: Backlog (drafted; awaiting scheduled implementation)
**Created**: 2026-12-05
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

## Story

As the TB operator (and later, as any collaborator who has
built a TB-based fork with proprietary content), I want a
scripted way to produce a **fresh-history branch** containing
just the current scrubbed working tree — ready to push to a
new public remote — so that:

1. TB can be launched to `eversole-learning` on launch day
   without leaking pre-scrub git history via `git log -S`
2. Any downstream TB fork (a customer-engagement fork like
   stalite3, for example) can publish a redacted version of
   itself without exposing proprietary content in history
3. The procedure is a reusable **tool**, not a one-time
   operator ritual

## Background

### Why fresh-history, not history rewrite

Two options exist for producing a clean public distribution
from a repo with sensitive content in git history:

- **(a) History rewrite** (`git filter-repo`): walks every
  commit, scrubs strings, produces new SHAs. Preserves
  commit structure but changes identity. Complex; requires
  careful handling of all refs; collaborator forks break.
- **(b) Fresh history** (orphan branch + initial commit):
  takes a snapshot of the current working tree and makes
  it the first commit of a new history. Loses development
  narrative; eliminates ALL history-based leaks.

Operator decision (2026-12-05): **fresh history (b)**.
Development narrative isn't valuable to public launch users;
they want a working TB. The 81 surviving user stories in
the working tree already document what features exist.

### Why make it a reusable tool

Operator decision (2026-12-05): any collaborator with a
proprietary TB-based fork will eventually want the same
capability — "publish a redacted version of my fork
without leaking proprietary content." Encoding the
procedure as `scripts/publish-redacted.sh` with a
scrub-targets config makes it a repeatable product
feature, not just a one-time launch ritual.

### Where this fits in the launch timeline

The script is a prep-for-launch artifact. It can be built
and tested in isolation now. Actual execution against
`eversole-learning/trainingbench` is unscheduled — happens
when the business is ready, timing TBD.

## Scope — MVP

### Config file

- **R1**: `.scrub-targets` text file at repo root. One
  pattern per line (regex or plain string, documented).
  Comments allowed (lines starting with `#`). Blank lines
  ignored. Captures all terms that must NOT appear in the
  redacted publication. Initial content for TB operator use:
  - `stalite`, `Stalite`, `stalite3`
  - `tedcorvette`, `sfevers`, `kweatherly`
  - `eversolejesse@gmail.com`, `admin_41727`
  - `jeversole` only in bare prose contexts — NOT
    `jeversole-consult` (legitimate TB attribution per
    operator decision 2026-12-05)
  - `/home/jeversole/` in filesystem-path contexts

  Users forking TB for their own projects provide their own
  `.scrub-targets` carrying their customer terms.

### Verification phase (R2-R5)

Before producing any redacted branch, the script verifies
the current working tree is already clean:

- **R2**: Grep each `.scrub-targets` pattern across all
  tracked files; fail with explicit output if any match.
- **R3**: Verify `git status` is clean (no uncommitted
  changes); fail if dirty.
- **R4**: Verify current branch is `main` (or
  operator-confirmed via explicit `--branch` flag);
  fail if on some other branch without confirmation.
- **R5**: Produce a pre-flight report — list of files that
  will be included in the redacted branch (from
  `git ls-files`), config file used, strings being checked
  for, result of the grep sweep. Report shown to operator
  before any mutation.

### Redacted-branch creation (R6-R9)

Only runs after R2-R4 pass:

- **R6**: Create an orphan branch (e.g., `launch-fresh` or
  operator-named via `--target-branch` flag) — `git checkout
  --orphan <name>`.
- **R7**: Compose a single initial commit:
  - All tracked files from current working tree at `HEAD`
  - Commit message: operator-supplied via `--commit-message`
    flag or `.scrub-targets` config-file metadata, falling
    back to a generic template.
  - Commit author: operator-supplied or `git config user`
    defaults.
- **R8**: Produce a post-commit report — summary of the
  new branch (commit SHA, file count, author, commit
  message), plus the `git log --all` state showing BOTH
  the old history AND the new orphan branch exist locally
  (operator can verify before pushing).
- **R9**: Do NOT push automatically. Report shows the
  operator exactly what to execute:

  ```
  Redacted branch ready: launch-fresh
  To push to a new remote:
     git remote add <name> <url>
     git push <name> launch-fresh:main
  ```

  Operator runs the push command manually after reviewing.

### Safety rails (R10-R13)

- **R10**: Never force-push. The script never calls
  `git push` at all — operator does.
- **R11**: Never run against a remote that's non-empty
  without explicit `--force-non-empty` flag. Separate
  verification step before any push.
- **R12**: `--dry-run` flag runs R1-R5 only (verification,
  no branch creation). Default for first-time use.
- **R13**: Existing orphan branch of the target name:
  prompt to overwrite or abort. No silent replacement.

### Documentation (R14-R15)

- **R14**: `docs/publish-redacted.md` — operator-facing doc
  explaining:
  - What the tool does and why
  - Fresh-history vs. history-rewrite tradeoff
  - How to write a `.scrub-targets` file
  - The full launch-day sequence (pre-flight → orphan →
    review → push → tag → announce)
  - Operator-only governance (requires repo-write access;
    not a self-serve tester tool)
- **R15**: `scripts/publish-redacted.sh --help` usage output
  matches the main documentation.

## Acceptance criteria

- **AC1**: Fresh checkout of TB at a known-clean commit:
  `./scripts/publish-redacted.sh --dry-run` runs the
  verification phase and reports "Working tree clean;
  ready to publish" (all R2-R4 checks pass).
- **AC2**: Deliberately inject a leak term into a tracked
  file: dry-run fails with explicit file+line output.
- **AC3**: Dirty working tree (uncommitted changes): dry-
  run fails with clear "uncommitted changes" message.
- **AC4**: `./scripts/publish-redacted.sh --target-branch
  launch-test --commit-message "test"` creates an orphan
  branch `launch-test` containing a single commit, with
  all current tracked files, correct commit message.
- **AC5**: Original branches (main, feature branches, etc.)
  are untouched after R7 runs.
- **AC6**: Operator can `git checkout main` and continue
  normal work without any residue from the redacted-branch
  creation.
- **AC7**: Operator can push the redacted branch manually
  to a fresh remote and the resulting remote has history
  consisting of exactly one commit (the orphan commit) —
  verified by `git log --oneline` on the remote.
- **AC8**: Tool is re-runnable: operator can delete the
  orphan branch, re-run, get an identical orphan commit
  tree (modulo timestamp).
- **AC9**: `--help` output explains flags clearly; docs
  link from `docs/publish-redacted.md`.

## Not in scope

- **History rewrite via git filter-repo** — orthogonal path
  not chosen.
- **Automated push to remote** — explicit operator action
  required (safety).
- **GitHub Release creation / tagging** — separate story
  when launch is scheduled.
- **Multi-commit fresh history** — single-commit MVP
  decided 2026-12-05. If operator later wants a split
  commit structure (by subsystem, etc.), separate story.
- **Config-driven file redaction** (scrubbing files INSIDE
  the published tree) — scope assumes working tree is
  ALREADY clean, which is the right invariant for a
  verify-and-publish tool. Scrubbing itself is TB-US-106
  pattern; this story verifies then publishes.
- **Self-serve collaborator permissions / governance** —
  the tool is operator-only; collaborator forks are
  operator-of-fork-only. Not a multi-tenant concept.
- **Signing / attestation of the redacted commit** — future
  consideration if trust-chain matters for the public
  launch.

## Design notes

### Why single-file config, not structured YAML

Operator decision (2026-12-05): keep the MVP simple. One
text file, one pattern per line, comments allowed. Testers
and collaborators can read and author it in 30 seconds.
Structured YAML / hooks are a Phase B expansion if the
simple form proves insufficient.

### Why the script never pushes

Pushing is irreversible. The one-time launch-day push is
exactly the kind of operation that should NOT be automated
— you want the operator to review the local redacted branch,
confirm the remote URL, possibly tag the commit, then
execute `git push` with full attention. The script hands
the operator a ready-to-push artifact, not a fait accompli.

### Collaborator use case concretely

A customer-engagement fork like stalite3 could run:

```bash
cd ~/customer3/
./scripts/publish-redacted.sh --target-branch public --dry-run
```

With `.scrub-targets` carrying the customer's proprietary
terms. If clean, operator of the fork then:

```bash
./scripts/publish-redacted.sh --target-branch public \
    --commit-message "Initial public release of customer-redacted TB fork"
git remote add public <public-url>
git push public public:main
```

Their customers get a clean-history redacted version. TB
operator stays out of it — each fork manages its own
publication.

### Relationship to TB-US-106 (the scrub)

TB-US-106 scrubbed the **working tree** of TB. TB-US-108
produces a **history-clean publication** of that scrubbed
working tree. They compose:

- **TB-US-106** — "what's in the files"
- **TB-US-108** — "what's in git history"

Neither alone is sufficient for a clean public launch.

### Deliberate decision: no automated rollback

If the script fails after R6 (orphan branch created but
R7 failed somehow), the operator sees the orphan branch
in `git branch -a` and can delete it manually
(`git branch -D <name>`). The script does NOT auto-delete
on failure — too much risk of destroying real work.

## Related

- TB-US-106 — pre-launch scrub of TB working tree
  (prerequisite — working tree must be scrubbed first)
- TB-US-107 — install script + smoke test (unrelated but
  concurrent)
- `.gitignore` — the orthogonal "never let this enter git
  in the first place" protection; TB-US-108 is a safety
  net for things that got in anyway
- Future: launch-day execution story (post-TB-US-108) that
  invokes this script against `eversole-learning/trainingbench`
  when the business says go
