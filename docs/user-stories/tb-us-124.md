# TB-US-124: Scrub operator-specific references from pre-launch story/doc files

**Status**: Completed
**Created**: 2026-12-13
**Completed**: 2026-12-13
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: `./scripts/publish-redacted.sh --dry-run` on
2026-12-13 after the clean-test walkthrough. Four leaks
found in files introduced by recent TB-US-109..123 work
— the operator's username and prior-engagement name
appeared in prose that would ship to the public repo.

## Story

As the TrainingBench maintainer about to publish to the
public `eversole-learning` repo, I need the working tree
to pass the `.scrub-targets` pre-flight check — no bare
`jeversole`, no `stalite`, no `/home/jeversole` leaking
through. Recent pre-launch work added four such
references that the publish script correctly flagged.

## Background

`.scrub-targets` holds POSIX regex patterns that must
not appear in any tracked file in the published orphan
branch. Patterns include `\bstalite[0-9]*\b` (prior
customer engagement) and `\bjeversole\b[^-]` (bare
operator username; preserves `jeversole-consult` which
is a legitimate pre-transfer attribution).

Four leaks from this session's commits:

1. `docs/user-stories/tb-us-115.md:154` — "Precedent:
   TB-US-106 scrub removed **stalite**/operator-local"
2. `docs/install-on-windows-wsl2.md:35` — "typing
   **`jeversole`** creates **`/home/jeversole`** as
   your home directory"
3. `docs/user-stories/tb-us-111.md:88` — captured shell
   prompt `jeversole@JEC-NUC-1:~/eel-win/tb-test$`
4. `docs/user-stories/tb-us-118.md:81` — operator's
   verbatim quote referencing `/home/jeversole`

## Scope

- **R1**: TB-US-115 — replace "stalite/operator-local"
  with "prior-engagement / operator-local" in the
  Precedent note.
- **R2**: install-on-windows-wsl2.md — replace the
  `jeversole` example with a generic `yourname`.
- **R3**: TB-US-111 — sanitize the captured shell
  prompt to `user@host:~/project$`.
- **R4**: TB-US-118 — redact the `/home/jeversole` in
  the operator quote to `/home/<username>`. Preserves
  the quote's narrative shape without leaking the
  actual path.
- **R5**: Re-run `publish-redacted.sh --dry-run` to
  confirm the scrub-target grep sweep is clean.

## Acceptance criteria

- **AC1**: `./scripts/publish-redacted.sh --dry-run`
  reports "Scrub-target grep sweep clean" with no
  pattern matches.
- **AC2**: Story-file narrative shape remains —
  resolutions, AC checks, design notes all still read.
  Only the specific operator-identifying tokens change.
- **AC3**: `docs/install-on-windows-wsl2.md` reads
  coherently with a generic username placeholder.

## Not in scope

- Automating scrub-target pre-flight on each commit
  (pre-commit hook). Would be nice; separate story.
- Reviewing historical TB-US-NNN stories (pre-109)
  for leaks. Those passed the TB-US-106 sweep and
  haven't been touched since.
- Scrubbing projmgmt-side records (operator-local
  notes). Not shipped; stays as-is.

## Design notes

### Why scrub, not exclude

The operator chose "scrub in place" over "exclude
docs/user-stories/ from publish." Rationale:
docs/user-stories/ IS part of TB's public story — "the
development history is stored as the stories themselves"
is a project principle. Scrubbing specific identifiers
preserves the narrative while removing PII.

### What stays

The commit history (SHAs, author names from git log)
still shows `jeversole-consult` and historical commit
messages — the publish script creates an orphan branch
with a single new commit, so prior history doesn't ship.

## Related

- Operator decision source: 2026-12-13 clean-test
  wrap, after full in-place checklist pass.
- Necessary precursor to running `publish-redacted.sh`
  for real (TB-US-108's actual publication step).
- Doc-only change; no version bump per TB-US-122.
