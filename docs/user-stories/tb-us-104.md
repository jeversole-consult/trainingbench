# TB-US-104: First-run seeder creates `tbench` chat user

**Status**: Completed
**Created**: 2026-11-24
**Completed**: 2026-11-24
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

## Story

As a new TB user running `start.sh` for the first time on a
fresh install, I want a **ready-to-use chat user account**
created automatically alongside the admin account, so I can
log in and start chatting with the shipped demo agent
(math-example) without first having to visit the admin UI and
hand-create a user.

The default chat user is named **`tbench`** — short for
TrainingBench and intentionally brand-aligned. The chat input
box is TB's primary user-facing surface, so the "first chat
user" is the first thing a new user actually interacts with.
Giving it a sticky, product-aligned name makes the first-run
experience feel intentional rather than improvised.

## Background

Today the first-run flow creates ONE user:

- `admin` (role=super), either with an env-provided password
  or an auto-generated 24-char random (written to
  `logs/first-run-admin.txt` for recovery).

A new user walking through TB for the first time hits this
sequence:

1. Start TB, see the random admin credentials banner.
2. Log in as `admin` (role=super).
3. Visit the admin UI.
4. Create a chat-role user manually.
5. Log out, log back in as the chat user to try the chat
   experience.

That's four extra steps between "I installed TB" and "I'm
using the chat." For a locally-running, trust-the-machine
deployment (TB's default stance — see TB-US-105), the friction
has no security payoff. A pre-created chat user with a well-
known default password behind a localhost-only interface is
safe and immediately useful.

## Scope

### Code changes

- R1: Update `backend/api/user_manager.py` `_init_database`
  flow. After the admin user is seeded, check whether ANY
  chat-role user exists. If zero chat users exist, create
  `tbench`:
  - username: `"tbench"`
  - user_type: `"chat"`
  - password: value of env var `DEFAULT_CHAT_PASSWORD`, or
    literal `"changeme"` if unset
  - email: value of env var `DEFAULT_CHAT_EMAIL`, or literal
    `"chat@localhost"` if unset
  - `must_change_password`: 1 (always force change on first
    login, regardless of whether password was env-provided
    or defaulted)

- R2: Add env-var fallbacks at the top of `user_manager.py`
  alongside the existing admin defaults:

  ```python
  DEFAULT_CHAT_USERNAME = os.getenv("DEFAULT_CHAT_USERNAME", "tbench")
  DEFAULT_CHAT_PASSWORD = os.getenv("DEFAULT_CHAT_PASSWORD", "changeme")
  DEFAULT_CHAT_EMAIL = os.getenv("DEFAULT_CHAT_EMAIL", "chat@localhost")
  ```

- R3: When `tbench` is seeded, print a short notice to stdout
  alongside the admin banner so first-start output tells the
  operator both accounts exist:

  ```
  Also created default chat user: tbench / changeme
  IMPORTANT: Change this password on first login.
  ```

- R4: Make `tbench` seeding **idempotent** on the same test as
  admin — only create if zero chat users exist. Operator
  deletions respected (if operator deletes `tbench`, it does
  not get recreated on next boot).

- R5: Make `tbench` seeding **opt-out-able** via env var
  `TB_SKIP_CHAT_SEED=1` for operators who want admin-only
  installs.

### Documentation

- R6: `docs/user-model.md` (added in the 1a.1 user-model
  follow-up) must describe BOTH pre-created users (`admin`
  and `tbench`) accurately.

- R7: `README.md` quick-start section updated with the
  two-account picture:

  ```
  First run creates two users:
    • admin   (role: super, password: auto-generated,
               see logs/first-run-admin.txt)
    • tbench  (role: chat, password: changeme —
               change on first login)
  ```

- R8: Archive file `logs/first-run-admin.txt` extended to
  mention both accounts if both were seeded.

## Acceptance criteria

- AC1: Fresh clone, no env vars, run `start.sh`: both `admin`
  and `tbench` are created; both exist in users.db after
  startup.
- AC2: `tbench` has role=chat and `must_change_password=1`.
- AC3: Operator can log in as `tbench` with password
  `changeme`, is immediately prompted to change password,
  and after change can reach the chat interface.
- AC4: Fresh clone with `TB_SKIP_CHAT_SEED=1`: only `admin`
  is created; no `tbench`.
- AC5: Fresh clone with `DEFAULT_CHAT_PASSWORD="my-dev-pw"`:
  `tbench` is created with that password; `must_change_password`
  is still 1 (we always force change on first chat login
  because the chat user may be shared and the convention is
  "the person using chat sets their own password").
- AC6: Existing install (upgrade): `tbench` is created IF
  zero chat users exist already. Existing chat users (like
  the legacy `chat_user` on operator-local DBs) suppress
  seeding.
- AC7: Running the admin CLI `python user_manager.py list`
  shows both accounts on a fresh install.

## Not in scope

- Role vocabulary changes (super/chat/training stays the
  same).
- Chat UI restyling or welcome-banner changes (TB-US-059
  handles those).
- Notifications on new-user creation (TB-US-104's scope
  — wait, this story IS 104. Notifications belong to a
  separate story, e.g., TB-US-106 when we draft it).
- Admin UI changes to the user-create form.

## Design notes

### Why `tbench` and not another name

- Branded: short form of TrainingBench, instantly product-
  aligned.
- Pronounceable: "tee-bench" or "tbench" both work in prose.
- Non-colliding: no existing user, service, or library has
  this name in our search.
- Not a human name: avoids the "who is this person" problem
  we're trying to eliminate across the audit.
- Future brand hook: "the tbench experience" / "ask tbench a
  question" reads naturally in marketing copy.

### Why always force password change on tbench, even with
env-provided password

The admin account skips `must_change_password` when the env
provides a password because the operator setting the env is
deliberately setting their own password. The chat user is
different — anyone using the chat may not be the same person
as the install operator. The convention "whoever first uses
chat sets their own password" is clearer than inheriting a
password the install operator chose.

### Why not auto-generate `tbench`'s password like we do for
admin

Two reasons:

1. **Local-first trust model (see TB-US-105)**: the typical
   first-run flow is on a localhost-only install where the
   operator wants to try the chat quickly. Hunting for a
   random password in a file for the chat user before even
   seeing the interface creates friction with zero security
   payoff on localhost.
2. **Documentation / demo videos / tutorials**: a known
   default (`tbench` / `changeme`) is predictable for tutorial
   authors, demo recordings, and getting-started documentation.
   `must_change_password=1` ensures the predictability doesn't
   carry forward as a security hole.

### Why `chat@localhost` default email

Parallels the `admin@localhost` convention. Explicitly a
placeholder — doesn't collide with real addresses, doesn't
imply the operator is someone specific, doesn't ship with
anyone else's email. Operator should set a real address via
the admin UI if they want the (future, TB-US-106)
notifications feature to reach this account.

### Egress vs ingress

Clarifying the trust model (per operator framing, 2026-11-24):

- **Egress** (TB reaching out to the internet) IS required
  during install: pip downloads, HuggingFace model weights,
  LLM provider API calls, future SMTP notifications. This
  story assumes normal egress is available.
- **Ingress** (someone reaching TB from the internet) is NOT
  required for basic use. TB's default stance is to run on
  localhost and serve the browser on the same machine. Making
  TB accessible externally is advanced — covered by TB-US-105
  (local-first deployment guide).

`tbench` with a known default password is safe under this
default stance: no one outside the operator's machine can
reach the login page.

## Related

- TB-US-049 — First-run admin-credentials file (the pattern
  this story extends)
- TB-US-057 — First-run seeder for the math-example agent
  (the pattern this story is modeled on)
- TB-US-105 — Local-first deployment guide (sibling story;
  explains the trust model that makes the `changeme` default
  acceptable)
- TB-US-106 — Notification infrastructure (future; gives
  `admin_email` and `tbench`'s email real purpose)
- 1a.1 user-model audit (projmgmt/docs/launch-readiness/
  1a.1-user-model-audit.md — internal audit identifying this
  gap)
