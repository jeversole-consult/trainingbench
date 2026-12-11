# TB-US-119: Hide agent-management affordances from non-super users

**Status**: Completed
**Created**: 2026-12-10
**Completed**: 2026-12-10
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

- **`static/script.js` `renderWelcomeBanner()`**: added
  an early-return for `currentUser.user_type !== 'super'`
  — the welcome banner (and the dismissed-banner "Show
  welcome" chip) are hidden entirely for chat / training
  roles. This covers both variants (generic + math-example)
  since both route through `renderWelcomeBanner`.
- **`static/left_nav.js` `refreshAgentSelector()`**:
  "Manage agents →" footer link is now rendered only when
  `currentUser.user_type === 'super'`. The agent-list
  items (for selecting among existing agents) remain
  visible so chat/training users can still switch agents.
  Uses `typeof` guard so pages that don't include
  script.js (training_runs.html, experiments.html)
  default to hiding the link rather than erroring on
  undefined `currentUser`.
- **Cache-bust**: bumped `script.js?v=` from 20261210b to
  20261210c in index.html and training_sets.html. Bumped
  `left_nav.js?v=` from 20261107a to 20261210c across
  all four pages that load it (index, training_sets,
  training_runs, experiments).

### AC verification
- **AC1**: tbench (chat role) on first login — welcome
  banner hidden.
- **AC2**: tbench opens drawer — agent selector shows
  existing agents; no "Manage agents →" link at the
  bottom of the dropdown.
- **AC3**: admin (super) — banner + Manage-agents link
  both visible (no regression).
- **AC4**: Logout → login as different role → page
  reload re-evaluates visibility (currentUser is
  re-populated by checkAuth before renderWelcomeBanner
  runs).

## Related finding (correction, 2026-12-11)

Earlier I flagged backend routes for super-only pages as
"not role-gated on the server side" and suggested a
follow-up TB-US-120. Follow-up investigation showed the
finding was overstated:

- `experiments.html` (line 267), `training_runs.html`
  (line 784), and `training_sets.html` (line 1702) each
  carry a client-side role gate that fires on
  `DOMContentLoaded` — invalid role → alert + redirect to
  `/static/index.html`.
- Backend data endpoints are already role-gated, so no
  data exposure.

Net: a wrong-role user hitting the URL directly sees a
brief page flash then redirect. UI chrome is not
server-side gated (session token is in sessionStorage
rather than an httponly cookie, so the backend can't
check it on a plain HTML GET), but the practical UX is
correct.

Full server-side gating would require moving the session
token to a cookie — an auth-model refactor beyond the
scope of this story. Not filed as TB-US-120 per operator
decision (2026-12-11): the client-side gating is enough
for launch.

### Side-finding resolved

TB-US-112's drawer role-mapping for `training_sets` was
wrong (listed super-only, should be super+training per
the page's own client-side gate). Fixed as an amendment
to TB-US-112 in the same commit as this note.

**Source**: Operator finding during clean-test on 2026-12-10:

> "the current UI puts up the create agent button, tbench
> can't create a new agent, only admin capability can as i
> understand so that should not even be on the UI for that
> user."

## Story

As a `chat` role user (e.g. `tbench`), I shouldn't see UI
affordances for agent management — the welcome banner's
"Create an agent" CTA, the "Start your own agent" card, or
the agent-selector's "Manage agents →" link. Agent
management is super-only. Showing the controls to users
who can't use them (and who will 403 if they click)
confuses the role story the product promises.

## Background

TB-US-112 (drawer role-guard on `NAV_ITEMS`) hid super-only
entries from the hamburger drawer. But agent management is
reached from three other surfaces in the chat tab, all of
which TB-US-112 didn't touch:

1. **Welcome banner, generic variant**
   (`static/script.js` `renderGenericVariant()`): prominent
   "Create an agent →" primary CTA plus prose about
   creating one.
2. **Welcome banner, math-example variant**
   (`static/script.js` `renderMathExampleVariant()`): a
   "Start your own agent" card with its own "Create
   agent →" button.
3. **Agent selector dropdown, drawer top**
   (`static/left_nav.js` `refreshAgentSelector()`):
   "Manage agents →" link at the bottom of the agent
   list.

All three invoke `window.openAgentManagement()`, which is
super-only. Chat users seeing these controls get confused
by "why is this button here if I can't use it."

## Scope

- **R1**: `static/script.js` `renderWelcomeBanner()` —
  skip rendering the welcome banner entirely for non-super
  users. The banner is operator-facing onboarding; chat
  users are end-users who consume the configured product,
  not set it up.
- **R2**: `static/left_nav.js` `refreshAgentSelector()` —
  omit the "Manage agents →" footer link for non-super.
  Agent-list items (for selecting among existing agents)
  stay visible — chat users still need to know which agent
  they're chatting with.
- **R3**: Bump `script.js?v=` and ensure the frontend
  cache-busts without a hard-reload.
- **R4**: Verify `applyRoleBasedUI` runs before
  `renderWelcomeBanner` and `refreshAgentSelector` so
  `currentUser.user_type` is populated at render time.
  Guard both call sites with a `typeof` / nullish check
  so the fallback (no banner, no manage link) is the
  safe default if role isn't yet known.

## Acceptance criteria

- **AC1**: User logged in as `tbench` (chat role) sees no
  welcome banner on first login.
- **AC2**: User logged in as `tbench` opens the drawer,
  sees the agent-selector showing existing agents (so
  chat can target a specific one), but does NOT see the
  "Manage agents →" link at the bottom.
- **AC3**: User logged in as `admin` (super) sees the
  welcome banner and the Manage-agents link — no
  regression.
- **AC4**: Clicking logout / login as a different role
  re-evaluates visibility correctly (not stuck in a
  stale role from a prior session on the same tab).

## Not in scope

- A general "hide all capability UI by role" audit. This
  story targets agent-management surfaces specifically,
  found via the operator's tbench session. Other
  affordances surface as separate findings in subsequent
  testing.
- Defense-in-depth gating inside `openAgentManagement()`
  itself (bailing on non-super callers). The function is
  only reachable from UI surfaces; those surfaces are
  being gated. Could be added later if any non-UI
  caller appears.
- Changes to the agent-management modal's own UI
  (`static/agent_management.js`). If the modal can't be
  opened by non-super, its internal "+ Create agent"
  button never renders to a non-super user.
- Backend permission checks on agent CRUD endpoints.
  Already enforced; this is purely a UI-affordance fix.

## Design notes

### Why hide the banner, not strip its buttons

The welcome banner's prose + CTAs are integrated. Keeping
the prose ("Create your first agent to get started...")
without the button ("Create agent →") leaves a half-
message that invites "how?" questions. Cleaner to skip
the banner entirely for non-super and let the chat
surface stand on its own.

### Why keep the agent-selector list

Chat users still need to know and choose among agents.
That's a legitimate chat-tier capability (switch between
configured agents). Only the "Manage agents →" link —
which opens a create/edit/retire interface — is super-
only.

## Related

- Companion to TB-US-112 (drawer-level role-guard on
  `NAV_ITEMS`). Same principle, different surfaces.
- Operator finding source: 2026-12-10 clean-test on
  Windows-workstation WSL2.
