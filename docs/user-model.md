# User model

TrainingBench ships with a simple role-based user system.
This doc describes what accounts exist on a fresh install,
how roles map to capabilities, and how to manage users.

---

## First-run accounts

When you start TrainingBench for the first time on a clean
install, **two user accounts are created automatically**:

### `admin` — role: super

The administrator account. Can configure everything, add/remove
other users, access all features.

- **Password**: auto-generated on first start, 24 characters,
  cryptographically random.
- **Where to find it**:
  - Printed to stdout when TB first starts (visible in the
    terminal that launched it).
  - Written to `logs/first-run-admin.txt` (chmod 600,
    owner-read-only) in case you missed the stdout banner.
    This file is auto-deleted after you successfully change
    the password.
- **First login**: you'll be forced to change the password.

### `tbench` — role: chat

The default chat user. Log in here to use the shipped demo
agent (math-example) via the chat interface — no admin
configuration needed first.

- **Password**: `changeme`
- **First login**: you'll be forced to change the password.
- **Why the known default**: TrainingBench's default trust
  model is a local-only install (see "Deployment" below).
  A predictable default password on `tbench` lets you log in
  immediately without hunting for credentials; the forced
  password change ensures the predictability doesn't carry
  forward.

### No other users are pre-created

In particular, no `training`-role users are seeded. You add
those from the admin UI after you log in as `admin`.

---

## Roles

| Role | Capabilities |
|---|---|
| **super** | Full access. Create/update/delete other users. All features. All admin surfaces. |
| **chat** | Simplified Q&A chat interface. No admin UI. Separate query log per user. |
| **training** | Chat plus the ability to rate answers and save training sessions. Used to build training sets for later PEFT runs. |

Role names describe **what the user does**, not **who they
are**. A domain expert using `training` role is still just
submitting prompts and feedback — the "domain fit" lives in
the RAG store, system prompt, and trained adapters, not in
the role vocabulary.

---

## Customizing first-run accounts

You can override any default via environment variables set
before first start (typically in a `.env` file).

### Admin account overrides

| Env var | Default | Effect |
|---|---|---|
| `DEFAULT_ADMIN_USERNAME` | `admin` | Pick a different admin username. |
| `DEFAULT_ADMIN_PASSWORD` | *(auto-gen)* | Skip auto-gen; use this password. Also skips `must_change_password=1`. |
| `DEFAULT_ADMIN_EMAIL` | `admin@localhost` | Admin's email metadata. |

### Chat account overrides

| Env var | Default | Effect |
|---|---|---|
| `DEFAULT_CHAT_USERNAME` | `tbench` | Pick a different chat-user name. |
| `DEFAULT_CHAT_PASSWORD` | `changeme` | Override the default. **Always forces password change on first login, regardless of this setting**, because the chat user may not be the install operator. |
| `DEFAULT_CHAT_EMAIL` | `chat@localhost` | Chat user's email metadata. |
| `TB_SKIP_CHAT_SEED` | *(unset)* | Set to `1` to skip creating the chat user entirely. Admin-only installs. |

---

## Idempotency and upgrades

- **Admin** is created only when the `users` table has zero
  rows. If you've deleted it, no replacement is created on
  next start.
- **Chat user** is created only when no `chat`-role user
  exists. If you have an existing chat user (e.g., a legacy
  install that pre-dates `tbench`), the seeder leaves it alone.
- **Both seeders respect operator deletions.** Once you
  intentionally remove a user, restarting TB does not
  recreate it.

---

## Managing users after first run

### Via the admin UI (super users only)

Log in as a super user, open the admin drawer, navigate to
**Users**. From there you can:

- Create new users of any role
- Change roles, emails, passwords
- Deactivate (soft-delete) users
- Reactivate deactivated users
- View the admin audit log (every admin action is logged)

### Via the CLI (local operator only)

```bash
venv/bin/python backend/api/user_manager.py list
venv/bin/python backend/api/user_manager.py create <username> <password> <type>
venv/bin/python backend/api/user_manager.py changetype <username> <new_type>
venv/bin/python backend/api/user_manager.py changepass <username> <new_password>
venv/bin/python backend/api/user_manager.py deactivate <username>
```

User types for `create` and `changetype`: `super`, `chat`,
`training`.

---

## Email field

Each user has an optional email address field. Today this is
stored metadata only — TrainingBench's current release does
not send email to users.

A future release will add notification infrastructure. When it
lands, filling in a real email on your admin account becomes
useful for events like training-run completion, experiment
failures, and admin audit events. For now, treat the email
field as a label.

---

## Password hashing

User passwords are stored hashed with SHA-256 plus a global
installation-wide salt (`PASSWORD_SALT`, auto-generated on
first start and written to `backend/db/.secrets`).

**Security note**: SHA-256 with a global salt is adequate for
localhost-only installs but not state-of-the-art for
internet-facing deployments. A future release will migrate to
bcrypt or argon2 with per-user random salts. If you're
exposing TrainingBench to the public internet, see the
deployment documentation for recommendations.

---

## Deployment context

TrainingBench's default trust model is **local-only**: the
application binds to `127.0.0.1` and is reached by a browser
on the same machine. Under this model:

- The predictable `tbench / changeme` default is safe — no
  one outside your machine can reach the login page.
- The forced password change still ensures per-user
  credentials once anyone is actually using the account.
- The admin auto-generated password is written to a chmod-600
  file that only your user can read.

Making TrainingBench accessible from the internet is possible
but requires additional setup (reverse proxy, TLS, stronger
password hashing, etc.). The deployment documentation covers
those options.

---

## Related files

- `backend/api/user_manager.py` — all user-management logic, including the `admin_audit` table and audit append/query helpers
- `backend/api/first_run_seeder.py` — shipped-demo agent seeding
- `backend/api/secrets_manager.py` — secret generation + persistence
