# TB-US-122: Reset version baseline to 0.0.0 and adopt pre-launch bump convention

**Status**: Completed
**Created**: 2026-12-11
**Completed**: 2026-12-11
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

- `backend/version.py` reset: `__version__` → `"0.0.0"`,
  `__version_info__` → `(0, 0, 0)`, `__build_date__` →
  `"2026-12-11"`, `__description__` reflects "pre-launch
  baseline."
- Inline docstring block documents the pre-launch bump
  convention: PATCH per fix, MINOR per feature, MAJOR
  reserved for public launch. No retrofit of past
  commits — history stands.

### AC verification
- **AC1**: `grep __version__ backend/version.py` →
  `__version__ = "0.0.0"`.
- **AC2**: `/version` endpoint returns the new value
  after backend restart.
- **AC3**: version.py's docstring now names the bump
  convention explicitly.

**Source**: Operator decision during clean-test wrap-up on
2026-12-11:

> "ok, at this point it is time to start managing the
> version number for these changes"
>
> [later]
>
> "we restart at this point moving forward"

## Story

As a TrainingBench operator about to ship a public launch,
I want the application version to accurately reflect code
state. The `__version__` in `backend/version.py` was `1.0.0`
with build date `2026-02-15` — aspirational and 10 months
stale. Resetting the baseline and establishing a forward-
only bump convention lets the launch version mean
something.

## Background

`backend/version.py` is the authoritative version source,
served via `GET /version`. The pre-launch testing cycle
(TB-US-109..121) exposed the staleness. Rather than
retrofit past commit SHAs with versions (requires
history rewrite), reset the baseline here and bump
forward.

## Scope

- **R1**: Set `backend/version.py` to `__version__ =
  "0.0.0"` with today's build date (2026-12-11) and a
  description that reflects "pre-launch baseline."
- **R2**: Document the pre-launch bump convention inline
  in `version.py`:
  - PATCH bump for bug fixes (0.0.1, 0.0.2, ...)
  - MINOR bump for feature-grade work (0.1.0, ...)
  - MAJOR bump reserved for public launch (1.0.0)
  - No retrofit of past commits — git history stands as
    is, version counter starts here.
- **R3**: Establish the forward convention: every future
  TB commit that affects runtime code bumps `__version__`
  (and `__version_info__` tuple) at least one level. Doc-
  only commits don't require a bump.

## Acceptance criteria

- **AC1**: `backend/version.py` reads `0.0.0` with build
  date 2026-12-11 after this commit.
- **AC2**: The `/version` endpoint returns this value
  after backend restart.
- **AC3**: The inline comment block in version.py
  documents the pre-launch bump convention so future
  commits know what rule to apply.

## Not in scope

- Cleanup of the stale `FEATURES` and `TECH_STACK` dicts
  in version.py (hardware-specific values like
  "RTX 3090" that don't match all installs). Flagged as
  a separate cleanup opportunity — not launch-blocking.
- Retrofit of past TB-US-109..121 commits with version
  numbers. History stands; CHANGELOG retrospective can
  be filed separately if wanted.
- Version UI surfaces (footer, about dialog). Current
  `/version` endpoint is the reference; UI consumers can
  pick it up later.
- Automation of the version bump (pre-commit hook or
  release script). Manual per convention for now.

## Design notes

### Why 0.0.0 not 0.1.0

Operator preference: "the 0.0.0 approach." A literal
starting point that treats the pre-launch baseline as
"nothing has been released yet" rather than "we're
already on the 0.1 track." Mathematically the lowest
semver; semantically honest.

### Why not retrofit

Rewriting the version field on past commits (TB-US-109,
TB-US-111, ..., TB-US-121) would require `git commit
--amend` or an interactive rebase, forcing a `git push
--force` on the remote. That would break any pulled
clones (including operator's test-machine checkout) and
violates the destructive-ops principle. Clean break here;
forward only.

## Related

- Operator decision source: 2026-12-11 clean-test wrap.
- Baseline covers all pre-launch work through TB-US-121.
- Future TB stories should bump version per this
  convention until public launch bumps to 1.0.0.
