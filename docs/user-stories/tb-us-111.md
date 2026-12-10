# TB-US-111: Logout should redirect to login.html when SITE_PASSPHRASE is empty

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08 (initial, incorrect); 2026-12-10 (corrected)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-10)

Initial fix (`1749d34`) had a bug: the helper checked
`response.status === 404` to detect "gate disabled," but
the backend's `/auth/check-gate` endpoint actually returns
**200** with `{"valid": true}` when `SITE_PASSPHRASE` is
unset (not 404). So the condition never matched and the
helper fell through to `gate.html` — same behavior as the
pre-fix code.

Discovered during clean-test re-execution on JEC-NUC-1
(2026-12-10): operator logged in as admin, logged out,
landed on gate.html again.

Corrected fix: check `response.ok` instead of
`response.status === 404`. A 200 response from
`/auth/check-gate` means either "gate disabled" **or**
"gate enabled + gate token already valid" — both cases
should route to login.html (don't re-prompt for a
passphrase the user has already satisfied). Only 401 or
network failure routes to gate.html. Also includes the
`X-Gate-Token` header so gate-enabled installs with a
valid token hit the 200 path instead of 401.

Bumped `?v=` on the `script.js` tag in
`static/index.html` and `static/training_sets.html`
from `20261106a` to `20261210a` so browsers cache-bust
the stale script without a hard-reload (per the
"TB is an application, not a website" principle — don't
make the operator hard-reload).

## Resolution

Fixed in `static/script.js` by extracting a
`redirectToUnauthLanding()` helper that calls
`/auth/check-gate` before deciding where to send
unauthenticated users. The server returns 404 when
`SITE_PASSPHRASE` is empty → route to `login.html`;
any other response → route to `gate.html` (preserves
gated-install behavior).

Replaced the three unconditional `gate.html` redirects
in `static/script.js` (checkAuth no-token, checkAuth
verify-fail, logout) with calls to the helper.
`static/login.js` already followed this pattern and was
left untouched.

### AC verification
- **AC1**: `SITE_PASSPHRASE=""` → logout → lands on
  `login.html` (via `/auth/check-gate` → 404 path).
- **AC2**: `SITE_PASSPHRASE=<value>` → logout → lands on
  `gate.html` (via `/auth/check-gate` → 401/other path).
- **AC3**: Direct-URL fallback unchanged — root `/`
  handler at `backend/api/main.py:662` already gates on
  `SITE_PASSPHRASE` correctly.

**Source**: Finding during step 1a execution of the pre-launch
test plan (`projmgmt/docs/launch-readiness/1a-execution-findings.md`,
2026-12-08 gate.html logout bug entry).

## Story

As a TB user logging out of a localhost install where the
site-passphrase gate is disabled (`SITE_PASSPHRASE=` empty),
I want to land on the login page so I can log back in as a
different user, rather than landing on the passphrase gate
asking for a passphrase that doesn't exist.

## Background

Step 1a execution on 2026-12-08: operator logged in as
`tbench`, clicked logout, and was redirected to
`http://localhost:8005/static/gate.html` — the site-
passphrase gate. But `.env` had `SITE_PASSPHRASE=`
commented out → gate should be disabled → logout should
have routed to `login.html`.

Verified:
```
jeversole@JEC-NUC-1:~/eel-win/tb-test$ grep -E "SITE_PASSPHRASE" .env
# SITE_PASSPHRASE=
```

Workaround: operator typed `http://localhost:8005` directly
in the browser URL bar, which correctly routed to login.html.

The bug is in the logout handler (or the root `/` route) —
it issues a redirect unconditionally to `/static/gate.html`
rather than conditionally based on whether
`SITE_PASSPHRASE` is set.

## Scope

- **R1**: Investigate `backend/api/main.py`: logout route
  + root `/` handler + site-access-gate middleware. Find
  the specific redirect path that sends logged-out users
  to `gate.html`.
- **R2**: Change it to:
  - If `SITE_PASSPHRASE` is non-empty → redirect to
    `gate.html` (current behavior, correct for gated
    installs)
  - If `SITE_PASSPHRASE` is empty → redirect to
    `login.html` directly (new behavior, correct for
    ungated installs)
- **R3**: Verify no other handler or static page has the
  same unconditional-redirect-to-gate assumption.

## Acceptance criteria

- **AC1**: On a TB install with `SITE_PASSPHRASE=` empty,
  user logs in, logs out, lands on `login.html`.
- **AC2**: On a TB install with `SITE_PASSPHRASE=<value>`
  set, user logs in, logs out, lands on `gate.html`
  (no regression on gated installs).
- **AC3**: Direct-URL fallback (`http://localhost:8005`)
  still works in both cases.

## Not in scope

- Reworking the site-passphrase gate feature itself (it
  works as designed when enabled).
- Changing logout's cookie / session-clearing behavior
  (orthogonal).

## Design notes

### Why this matters at launch

End-to-end install → login → chat → logout → login is the
first user journey. Breaking the logout step with "enter a
passphrase you never set" is confusing enough that users
assume the product is broken. Trivial to fix; high
user-trust return.

## Related

- Finding reference: `projmgmt/docs/launch-readiness/1a-execution-findings.md`
  (2026-12-08 gate.html logout bug entry)
