# TB-US-111: Logout should redirect to login.html when SITE_PASSPHRASE is empty

**Status**: Backlog (drafted; not yet in flight)
**Created**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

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
