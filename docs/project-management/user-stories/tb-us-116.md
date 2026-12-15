# TB-US-116: Default admin password to `changeme` + force change — drop auto-gen + file write

**Status**: Completed
**Created**: 2026-12-08
**Completed**: 2026-12-08
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Resolution

Collapsed the admin seed path to the same shape as `tbench`:
`admin / changeme + must_change_password=1`. Env-override
(`DEFAULT_ADMIN_PASSWORD` in `.env`) still wins and ships
`must_change=0` for dev/CI.

- `backend/api/user_manager.py` — env-unset path now uses
  the module-level `DEFAULT_ADMIN_PASSWORD` constant
  (which defaults to `"changeme"`). Removed
  `_write_first_run_admin_file` (dead) and `secrets`
  import. Banner body simplified. Kept
  `_delete_first_run_admin_file` + `FIRST_RUN_ADMIN_FILE`
  constant so upgrade installs with a pre-TB-US-116 file
  on disk still get cleanup on first password change.
- `install.sh` — Replaced `logs/first-run-admin.txt`
  read-back with a default of `"changeme"` after
  prefering the stdout banner (handles env-set override
  installs). Completion message now prints
  `admin / changeme` instead of the file pointer.
- `scripts/smoke-test.sh` — Same pattern: drop the file
  read-back, default admin password to `"changeme"`.
- `README.md` — "First-run creates two users" bullet now
  reads `admin / changeme + change on first login` (no
  file reference).
- `INSTALL.md` — Four sites rewritten:
  - Env-var reference row for `DEFAULT_ADMIN_PASSWORD`
  - Step 5 first-boot side-effects bullet
  - Step 5 "Confirm server up" first-login flow
  - Troubleshooting rows (3 rows condensed to 3 simpler
    rows)

### AC verification
- **AC1**: Fresh install (users.db absent, env unset) →
  admin password = "changeme", `must_change_password=1`.
- **AC2**: No `logs/first-run-admin.txt` created.
- **AC3**: `DEFAULT_ADMIN_PASSWORD=foo` in `.env` →
  admin password = "foo", `must_change_password=0`.
- **AC4**: Forced-change flow (TB-US-049 R3-R5)
  unchanged — admin logs in with "changeme", gets forced
  to change page, sets new password, lands in chat.
- **AC5**: `install.sh` completion line shows
  `admin / changeme`; `scripts/smoke-test.sh` logs in
  with the known default. End-to-end smoke still green.
- **AC6**: README.md Install section + INSTALL.md
  first-login flow describe the new behavior without
  file references.

### Supersedes

TB-US-049 R1 (auto-gen random passphrase) and R2
(chmod-600 file write) are walked back by this story.
TB-US-049 R3-R5 (forced change on first login,
`must_change_password` column, change-page delete-on-
success) are retained unchanged and still accurate.

**Source**: Operator UX feedback on 2026-12-08 during the
step 1a clean-test preparation:

> "i don't like going to the file to get the one time
> admin password"

## Story

As a TB operator doing a first install, I want the admin
account to seed with a known shared password
(`changeme`) that I must change on first login — matching
how the `tbench` chat user already behaves — so I don't
have to `cat logs/first-run-admin.txt` or scroll back
through uvicorn stdout to recover an auto-generated
credential.

## Background

TB-US-049 (2026-10-17) gave the admin account a secure
boot path: if `DEFAULT_ADMIN_PASSWORD` was unset, generate
a 24-char random passphrase, write it to
`logs/first-run-admin.txt` (chmod 600), banner it on
stdout, and force a password change on first login. The
operator could recover it from the file if they missed
the stdout banner.

In operator-walkthrough reality — especially on a WSL2
install where stdout scroll-back is noisy — "go read
logs/first-run-admin.txt" is a terrible first-touch
moment. The `tbench` user already demonstrates a cleaner
pattern: ship with password `changeme` + `must_change_password=1`.
First login forces a change, so the window of exposure
is the install→first-login gap only.

For TrainingBench's positioning (LAN / localhost
installs, operator-controlled machines), this is an
acceptable trade. Public-internet installs can still
override with `DEFAULT_ADMIN_PASSWORD` in `.env`.

## Scope

- **R1**: `backend/api/user_manager.py` — change
  env-unset admin seed path from `secrets.token_urlsafe(18)`
  to literal `"changeme"`. Keep `must_change_password=1`
  on the unset path. Preserve env-set behavior
  (`DEFAULT_ADMIN_PASSWORD` in env → use as-is, `must_change=0`).
- **R2**: Stop writing `logs/first-run-admin.txt`. Remove
  the call to `_write_first_run_admin_file` in the seed
  path and drop the function. Keep
  `_delete_first_run_admin_file` so upgrade installs with
  a legacy file still clean it up on first change.
- **R3**: Update the stdout banner to the simpler form
  (username / password / force-change notice only).
- **R4**: `install.sh` — replace the `logs/first-run-admin.txt`
  readback at line ~530 with a known default
  (`changeme`). Update the completion-message line at
  ~611 to show `admin / changeme`.
- **R5**: `scripts/smoke-test.sh` — same pattern as R4
  for lines ~55-57.
- **R6**: Update user-facing docs: `README.md` admin
  description, `INSTALL.md` first-login flow and
  troubleshooting rows that reference the file.

## Acceptance criteria

- **AC1**: Fresh install (users.db absent,
  `DEFAULT_ADMIN_PASSWORD` unset) → admin user seeded
  with password `changeme` + `must_change_password=1`.
- **AC2**: `logs/first-run-admin.txt` is not created on
  fresh install.
- **AC3**: Operator setting `DEFAULT_ADMIN_PASSWORD` in
  `.env` still gets that password with
  `must_change_password=0` (dev/CI path unchanged).
- **AC4**: Login as `admin / changeme` on a fresh install
  → forced password change flow fires (unchanged
  TB-US-049 R3-R5 behavior).
- **AC5**: `install.sh` completion message shows the
  known credentials; smoke-test still succeeds against a
  fresh install.
- **AC6**: README.md Install section + INSTALL.md
  first-login flow describe `admin / changeme + force
  change` with no file references.

## Not in scope

- Removing all historical references to
  `logs/first-run-admin.txt` from
  `docs/design/first-run-onboarding.md`,
  `docs/project-management/user-stories/tb-us-049.md`, or other historical
  records. Those are permanent — see
  `principle_stories_are_documentation`.
- Sweeping updates to secondary user-facing docs
  (`docs/pages/install.md`, `docs/pages/getting-started.md`,
  `docs/user-model.md`, `CONTRIBUTING.md`,
  `docs/release/ui-acceptance-checklist-template.md`).
  Can be a separate story if operator wants.
- Adding a password-strength hint to the forced-change
  page. Current validation (min 10 chars per TB-US-049)
  stands.

## Design notes

### Security trade

Window of admin-password exposure is install→first-login.
On LAN/localhost installs (TB's positioning), this is
acceptable. If an operator wants stronger first-boot
security, `DEFAULT_ADMIN_PASSWORD=<strong>` in `.env`
before first run still works (unchanged env-set path).

### Why keep `_delete_first_run_admin_file`

Upgrade installs that were seeded under the old
auto-gen path may still have a `logs/first-run-admin.txt`
on disk. Current `change_password` flow deletes it. Keep
that cleanup so the file doesn't linger after an upgrade.

### Supersedes behavior from TB-US-049

TB-US-049 remains the record of the original decision.
This story records the walkback to the simpler default.
Both stories stand as the history; the current behavior
is this story's.

## Related

- Operator feedback: 2026-12-08, before clean-test
  re-execution on JEC-NUC-1 WSL2.
- Supersedes TB-US-049 R1-R2 auto-gen + file-write path.
