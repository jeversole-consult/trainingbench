# TB-US-112: Frontend role-guard — hide super-only nav entries at the drawer level

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08 (initial); 2026-12-11 (role-mapping correction)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-11)

Initial role mapping classified `training_sets` as
super-only. Audit of the per-page client-side role gates
during TB-US-119 work revealed `static/training_sets.html`
at line 1702 allows **both** `super` and `training` roles
on the page itself — training users need access to
training_sets as part of their legitimate workspace.

Corrected drawer entry in `static/left_nav.js`:
`training_sets` → `['super', 'training']`. `training_runs`
and `experiments` remain super-only (correct per their
own page-level gates).

Bumped `left_nav.js?v=` from 20261210c to 20261211a across
all four pages that load it.

## Resolution

Added a `roles` field to each `NAV_ITEMS` entry in
`static/left_nav.js:15-28` and exposed a
`refreshNavItemVisibility(userType)` helper via
`window.__tbNavRefreshVisibility`.

Role mapping (mirrors existing `tabPermissions` in
`static/script.js`):
- `chat` → super, training, chat
- `history` → super, training
- `upload`, `scrape`, `powersearch`, `compare`, `search`,
  `manage` (Documents), `databases` → super only
- `training_sets`, `training_runs`, `experiments` → super
  only (per story)

Wired `applyRoleBasedUI` in `static/script.js` to call
`__tbNavRefreshVisibility(userType)` once the user type is
known. Backend permission checks remain authoritative; this
is purely a drawer-affordance filter.

### AC verification
- **AC1**: User logged in as `tbench` (training role) opens
  the drawer and sees Chat + Query History only — no
  `experiments`, `training_sets`, or `training_runs`.
- **AC2**: User logged in as `admin` (super) opens the
  drawer and sees all entries.
- **AC3**: Backend 403s unchanged — defense in depth
  retained.
- **AC4**: `#tb-nav-admin-group` footer gating unchanged.

### Known limitation (acceptable at launch)

`training_runs.html` and `experiments.html` do not include
`script.js`, so `applyRoleBasedUI` does not fire on those
pages — the drawer renders unfiltered there. Not a user-
visible issue at launch: non-super users can't reach those
pages (backend-gated). Filed as a follow-up candidate if
non-super pages gain more coverage later.

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-08 UI-1 entry).

## Story

As a non-super user (chat or training tier), when I open the
hamburger / left drawer, I should see ONLY the entries my
role is allowed to use. Entries that will 403 on click
(experiments, training_sets, training_runs, etc.) should not
appear at all — so the UI matches the role-model promise
rather than exposing admin-only surfaces to all users.

## Background

Step 1a execution on 2026-12-08: operator logged in as
`tbench` (training-tier), opened the left drawer, and saw
items including `experiments`, `training_sets`,
`training_runs` — endpoints that backend-side already
require super role and will return 403 on click. The
frontend drawer renders the full `NAV_ITEMS` array regardless
of role.

**Location**: `static/left_nav.js:15-28` — `NAV_ITEMS` is a
flat const array with no role-gating.

Backend enforcement is already correct (super-only endpoints
return 403). This is purely a UI affordance issue: the
drawer should not advertise capabilities the user cannot use.

Admin-tier entries already live in `#tb-nav-admin-group`
(per the `project_admin_tier_drawer_footer` memory). The
same principle — super-only entries go in a visually and
semantically distinct super-only group — applies here.

## Scope

- **R1**: Add a `roles` / `visibleTo` field to entries in
  the `NAV_ITEMS` array, enumerating which roles should see
  each entry. Default: visible to all authenticated roles.
- **R2**: Update the drawer-render logic to filter entries
  by the currently-logged-in user's role before rendering.
- **R3**: Classify the current entries:
  - `experiments` → super only
  - `training_sets` → super only (TBD — confirm with
    backend permission check)
  - `training_runs` → super only (TBD — confirm)
  - Chat → all roles
  - (plus any others currently in `NAV_ITEMS`)
- **R4**: Verify the `#tb-nav-admin-group` super-only
  footer pattern is NOT duplicated by this change — this
  story is about main-nav entries, not admin-group entries.

## Acceptance criteria

- **AC1**: User logged in as `tbench` (training role) opens
  the drawer and does NOT see `experiments`,
  `training_sets`, `training_runs`, or any other
  super-only entries.
- **AC2**: User logged in as `admin` (super role) opens the
  drawer and sees all entries, same as current behavior.
- **AC3**: Backend 403s on super-only endpoints remain
  unchanged (defense in depth — this story is additive UI,
  not replacement security).
- **AC4**: No regression on the `#tb-nav-admin-group`
  footer group (it already gates correctly).

## Not in scope

- Backend permission changes.
- A full role-based access control refactor. This is a
  targeted drawer-level filter.
- UI changes to the entries themselves (names, icons,
  ordering).

## Design notes

### Why this matters at launch

New TB users logging in and seeing unclickable admin
surfaces creates confusion ("why can't I click this?")
and leaks internal architecture to end users. First-run
polish issue — small change, high UX return.

### Current role model

- `super` — admin tier (full access)
- `training` — training-mode user
- `chat` — chat-mode user

First-run seeding creates `admin` (super) and `tbench`
(training) per TB-US-049.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-08 UI-1 entry)
- Admin-tier drawer-footer group precedent (memory:
  `project_admin_tier_drawer_footer`, TB-US-062 coordinator)
