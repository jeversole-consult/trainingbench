# TB-US-123: Centralize copyright notice in version.py; update to Eversole Learning, LLC

**Status**: Completed
**Created**: 2026-12-13
**Completed**: 2026-12-13
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

**Source**: Operator directive 2026-12-13:

> "i need a story to update the copyright statement throughout
> the displayed pages and the source code. it needs to change
> from the current statement to Copyright 2026 Eversole
> Learning, LLC All rights reserved"
>
> [later]
>
> "centralize in version.py"

## Story

As the TrainingBench maintainer preparing a public launch
under Eversole Learning, LLC, I want:
1. The copyright notice updated from the current "© 2025-2026
   Jesse Eversole Consulting" to reflect the LLC as rights
   holder.
2. The notice centralized in `backend/version.py` so future
   updates (new year, entity change) are a one-line edit
   rather than touching every HTML page.

## Background

Four UI footers displayed the old attribution verbatim:
- `static/gate.html:160`
- `static/login.html:172`
- `static/index.html:808`
- `static/training_sets.html:682`

README.md line 90 also carried a short attribution
("© Eversole Learning, LLC") without a year.

Five independent strings. No centralization.

## Scope

- **R1**: Add `__copyright__` constant to
  `backend/version.py`. Value:
  `Copyright 2026 Eversole Learning, LLC. All rights reserved.`
- **R2**: Expose it via `get_version_info()` so the
  existing `/version` endpoint returns it alongside
  `version`, `build_date`, `description`.
- **R3**: Create `static/footer.js` — a tiny helper that
  fetches `/version` on DOMContentLoaded and populates any
  element with class `tb-footer-copyright`. One source of
  truth; multiple footers subscribe.
- **R4**: Update the four HTML footer spans to use the new
  `tb-footer-copyright` class with empty content; include
  `footer.js` on each page.
- **R5**: Update README.md line 90 from
  `© Eversole Learning, LLC` to the full
  `Copyright 2026 Eversole Learning, LLC. All rights reserved.`
  — README is markdown, not JS-injectable, so this is a
  direct text edit.
- **R6**: Bump version to 0.0.1 per TB-US-122 convention.

## Acceptance criteria

- **AC1**: `/version` endpoint returns a `copyright` field
  with the new string.
- **AC2**: Each of the four footer pages shows the new
  copyright string once `footer.js` has run (brief empty
  flash at first paint is acceptable — footers are below
  the fold).
- **AC3**: README.md's License section shows the new
  string.
- **AC4**: `git grep "Jesse Eversole Consulting"` returns
  zero matches.
- **AC5**: Future year/entity changes = one line in
  `backend/version.py`, no HTML touches required.

## Not in scope

- Adding copyright headers to Python / JavaScript source
  files. Operator specified "existing statements only" by
  asking to centralize what's already there, not add new
  headers across the repo.
- Changing the LICENSE file. It's verbatim Apache 2.0
  boilerplate; the `[yyyy] [name of copyright owner]`
  placeholder at line 190 is an example template within
  the Apache text, not a filled-in notice.
- Touching CONTRIBUTING.md references to "Eversole
  Learning, LLC" (those are maintainer attributions, not
  copyright notices per se).
- Rendering the copyright server-side via Jinja2 templates.
  Client-side fetch keeps the codebase simple; the first-
  paint empty-span flash is invisible in practice.

## Design notes

### Format chosen

Normalized to standard legal form: `Copyright 2026 Eversole
Learning, LLC. All rights reserved.` (period after LLC,
single space before "All," trailing period). Operator's
verbatim string had a double space before "All" which
read as a typo. If verbatim is wanted, one-line edit in
`backend/version.py`.

### Apache 2.0 vs "All rights reserved"

"All rights reserved" is a Berne Convention vestige and
coexists with permissive licenses — copyright is retained
by the owner; the Apache 2.0 license grants specific
reuse rights. Phrasing in the footer is idiomatic, not
contradictory. LICENSE file remains the authoritative
grant.

### Why class not ID

Multiple footer surfaces may want the same string on a
single page (e.g., future about-dialog). Class-based
selector supports N elements; ID is single-element.

## Related

- Operator decision source: 2026-12-13.
- Successor to the per-file hardcoded attribution pattern
  (introduced pre-TB-US-109). Centralization pattern can
  extend to other project-wide strings later if needed.
