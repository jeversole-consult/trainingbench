# TB-US-121: Left-nav drawer should default to closed on page load

**Status**: Completed
**Created**: 2026-12-11
**Completed**: 2026-12-11
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

Removed the "Restore persisted state" block from
`injectNav()` in `static/left_nav.js`. Drawer now always
starts closed on page load; hamburger button is the only
way to open. The `localStorage.setItem` writes in
`openNav` / `closeNav` remain — harmless dead writes,
cleanup deferred.

Bumped `left_nav.js?v=` from 20261211a to 20261211b
across all four pages.

### AC verification
- **AC1** / **AC2**: drawer starts closed regardless of
  localStorage `tb_nav_open` value — the read is simply
  gone.
- **AC3**: hamburger open/close toggle unchanged; page
  navigation always re-runs `injectNav` which starts
  closed.
- **AC4**: Escape / backdrop / item-click close methods
  untouched.

**Source**: Operator finding during clean-test on 2026-12-11:

> "upon 1st login the left nav shows up and i have to close
> it. looks a bit clunky, maybe better to not open the
> left nav bar on login"

## Story

As a TrainingBench user logging in (or refreshing a page),
the hamburger drawer should start closed. I open it with
the hamburger button when I need it; I shouldn't have to
close it first on every page load.

## Background

`static/left_nav.js:260-264` restores a persisted drawer
state from `localStorage.tb_nav_open`. Once the user opens
the drawer, the state is saved to `true`; every subsequent
page load auto-opens the drawer. The intent was convenience
("remember my preference"), but the effect is "drawer blocks
the page content until I close it on login" — which is the
opposite of what feels polished.

Fresh-install browsers (no localStorage value) see the
drawer closed as intended. Browsers that have EVER had the
drawer open carry that state across sessions, installs, and
logins.

## Scope

- **R1**: Remove the "restore persisted state" block in
  `injectNav()`. Drawer always starts closed on page load.
- **R2**: Hamburger button remains the only way to open the
  drawer. Close methods (Escape, backdrop click, item
  click, in-drawer back-arrow) are unchanged.
- **R3**: Leave the `localStorage.setItem(NAV_STORAGE_KEY,
  ...)` calls in `openNav` / `closeNav` in place — they're
  dead reads now but harmless; removing them is a separate
  cleanup.
- **R4**: Bump `left_nav.js?v=` to cache-bust.

## Acceptance criteria

- **AC1**: Fresh login (or page refresh) with no
  `tb_nav_open` localStorage key → drawer closed. No change
  from prior behavior for new users.
- **AC2**: Fresh login with `tb_nav_open=true` already in
  localStorage (from prior session) → drawer still closed.
  This is the regression fix.
- **AC3**: User clicks hamburger → drawer opens. Click
  again → closes. Navigation / refresh → back to closed
  (regardless of last state).
- **AC4**: Other drawer close methods (Escape, backdrop,
  item click) still work.

## Not in scope

- Removing the dead `localStorage.setItem` writes in
  `openNav` / `closeNav`. Harmless; defer to a cleanup
  story if we ever revisit drawer state.
- Changing the within-session drawer behavior when the
  user clicks between TB's pages (index → training_sets →
  index). Current behavior is each page load re-runs
  `injectNav`, so the drawer closes on every navigation
  — which is what the operator reportedly prefers anyway.
- A drawer pinned-open mode for operators who want it
  persistent. Could add later if demand arises.

## Design notes

### Why remove the restore, not clear localStorage on login

Clearing localStorage on login requires a login-aware code
path in left_nav.js, and only addresses the "prior-state-
leaks" symptom. Removing the restore entirely is simpler,
has one behavior (drawer starts closed), and matches the
operator's stated UX preference.

### Discoverability

The hamburger icon at top-left is small but visible. Users
who need the drawer will find it. The one-click cost of
opening when needed is lower than the one-click cost of
closing when not needed, because "when needed" is the less
frequent case.

## Related

- Operator finding source: 2026-12-11 clean-test on
  Windows-workstation WSL2, post-TB-US-119.
- Companion to TB-US-112 / TB-US-119 as part of the
  pre-launch UI-polish arc.
