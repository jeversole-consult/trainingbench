# TB-US-132: Delete unvalidated docs/install/linux.md; narrow Linux coverage

**Status**: Completed
**Created**: 2026-12-18
**Completed**: 2026-12-18
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator flag 2026-12-18 during the Linux Track A
dress-rehearsal prep:

> "how did Arch and openSUSE get in there, no work has been
> done on those distros"

## Story

As the TrainingBench maintainer about to publish, I shouldn't
ship install instructions for distros we haven't validated.
TB-US-129's `docs/install/linux.md` contained Fedora/RHEL, Arch,
and openSUSE sections authored from package-registry lookups,
not empirical installs. A reader on any of those distros who
follows the commands might hit undocumented friction (wrong
package names, missing deps, distro-specific build-tool
quirks) and bounce — exactly the first-touch bad experience
the pre-launch arc has been trying to eliminate.

## Background

TB-US-129's own story notes explicitly acknowledged the lack
of empirical testing: "the doc is based on package-registry
lookups, not empirical validation." That self-written
justification let unverified content ship. Operator flagged
the issue reviewing the finished doc.

### What has actually been tested

- Ubuntu 24.04 via WSL2 (TB-US-118, multiple full installs)
- Mac Apple Silicon (TB-US-130)
- Debian (about to — homelabAI runs Debian, Linux Track A test
  underway)

Fedora/RHEL, Arch, openSUSE: speculation, not validation.

### What Debian actually needs

Debian's apt commands for TB's prereqs are identical to
Ubuntu's — same package names, same apt syntax. A Debian
user follows `INSTALL.md` directly with zero friction. No
separate doc needed.

## Scope

- **R1**: `git rm docs/install/linux.md` — delete the
  unvalidated doc.
- **R2**: Update `INSTALL.md` Supported-environment OS bullet:
  - Remove the pointer to the deleted doc.
  - Add a brief note that Debian is near-identical to Ubuntu
    for the package names TB needs and follows the same
    walkthrough.
  - Note explicitly that Fedora/Arch/openSUSE are not yet
    validated (honest status, not blanket rejection).
- **R3**: Amend TB-US-129 to note the doc was removed by
  this story. TB-US-129 remains Completed per
  "stories are permanent" — the amendment records the
  outcome.

## Acceptance criteria

- **AC1**: `docs/install/linux.md` no longer exists.
- **AC2**: `git grep "docs/install/linux\.md"` returns only
  references in TB-US-129's story file (historical) and this
  story file.
- **AC3**: INSTALL.md's Supported-environment OS bullet reads
  honestly: Ubuntu + Debian supported via INSTALL.md;
  Fedora/Arch/openSUSE not yet validated.
- **AC4**: Scrub pre-flight clean.

## Not in scope

- Testing on Fedora/Arch/openSUSE now. Separate stories if
  and when an operator or contributor validates each.
- Deleting TB-US-129's story file. Stories are permanent;
  the amendment on TB-US-129 records that the doc it
  produced was later removed.

## Design notes

### Why not keep with a disclaimer

A big "UNTESTED" banner over the unverified sections asks
readers to roll the dice. They might get through fine or
hit friction we can't help them with. Honest status
("not validated") in INSTALL.md is clearer than a disclaimer
on partial content.

### Why Debian passes without its own doc

Debian stable uses the same `apt install` syntax and the
same package names (`python3`, `python3-pip`, `python3-venv`,
`tesseract-ocr`, `poppler-utils`, `build-essential`, `zstd`,
`git`) as Ubuntu 24.04 LTS. A Debian user doesn't diverge
from INSTALL.md at any step. No prologue needed; a single
sentence in INSTALL.md names the equivalence.

## Related

- Supersedes TB-US-129's output. TB-US-129 remains Completed
  with an amendment pointing here.
- Doc-only; no version bump per TB-US-122.
