# TB-US-107: Install script + lock files + smoke test

**Status**: In Progress — Phase A active
**Created**: 2026-12-05
**Author**: Jesse Eversole
**Commit hash(es)**: <filled in on completion>

**Phase split (operator decision 2026-12-05)**:

- **Phase A** — core install + smoke test, Linux-only, no
  OS-aware branching, no lock files. Delivers a working
  `install.sh` for Ubuntu 24.04 that walks through prereqs,
  installs, and verifies via smoke test. Validates the core
  pattern before building out the matrix.
  Scope: R1-R2, R4, R6-R27, R28-R31, R32, R35 (install.sh,
  smoke-test.sh, prereq checks, walkthrough prompts,
  execution, smoke test, failure handling, basic doc
  updates).

- **Phase B** — OS awareness, lock files, contributor path.
  Adds per-OS-release lock-file resolution, supported-
  platforms list, contributor path for untested platforms.
  Scope: R3, R5, R13 (lock-file resolution in walkthrough),
  R33-R34 (contributor docs + SUPPORTED_PLATFORMS.md).

Demo artifact download (R20) resolved via **option C**
(operator decision 2026-12-05): no pre-trained adapter
hosting at this stage. The optional demo-seed step invokes
`scripts/download_gsm8k.py + scripts/prep_math_example_jsonl.py`
to produce training/eval JSONL files locally. Track A users
train their own adapter from there; Track B users have the
data but cannot train locally and are directed at the
methodology/results documentation.

## Story

As a new TrainingBench user — especially the first external
testers and, eventually, the first public downloaders — I
want to run a single install command that walks me through
TrainingBench setup, pins dependencies to a known-tested
state for my platform, verifies the install actually works
end-to-end, and tells me clearly what to do if something
fails, so that I can reach a working TrainingBench without
hitting one-component-at-a-time failures that erode my
confidence before I ever get to the product itself.

TB's current install model is a prose walkthrough in
`INSTALL.md`. A sophisticated user can work through it. A
typical user will hit a system-binary gap, a CUDA/driver
mismatch, or an opaque pip error at step 7 and give up.
Adoption is highly sensitive to the one little failure
that the current docs don't protect against.

## Background

### What exists today

- `requirements.txt` — intent-level dependency list with
  `>=` lower-bound pins
- `INSTALL.md` — step-by-step prose install walkthrough,
  Linux-GPU primary, some Mac/Windows mentions
- `scripts/download_gsm8k.py` + `scripts/prep_math_example_jsonl.py`
  — optional post-install demo seeding
- `trainingbench.service` — systemd unit template
- `.env.example` — env var template with embedded commentary
- First-run flow in `backend/api/user_manager.py` auto-seeds
  the `admin` + `tbench` accounts

### What's missing

- No install script
- No pinned/locked deps (same `>=` constraints get resolved
  to different exact versions over time → silent drift)
- No OS-aware install path
- No per-release validation signal ("has anyone tested this
  on your platform?")
- No post-install smoke test
- No install-time failure diagnostics beyond "pip said no"

### Design decisions resolved in prior conversation (2026-12-05)

- **Install style**: Level 3 walkthrough wizard as primary
  path, with `--defaults` flag for repeat / scripted use.
- **Tier split**: Track A (GPU, PEFT-capable) vs. Track B
  (CPU-only, Ollama/OpenAI provider). Script auto-detects
  and prompts accordingly.
- **Demo artifacts**: both pre-trained adapters and
  documentation ship as downloadable at install time (not
  committed to repo).
- **Compatibility management**: per-OS-release lock files
  (`requirements.lock.linux-ubuntu-24.04`, etc.).
  Linux-first; Windows/Mac added as later test-plan
  sub-steps validate those platforms.
- **Untested platforms**: install.sh offers
  "attempt-unlocked" option with explicit warning; does
  NOT bail. Enables contributor scaling.
- **Compatibility scope**: matches the actual problem's
  severity — defensive prereq check, explicit failure
  messages, re-runnable from partial failure, SHA stamp
  in install manifest, Level-3 smoke test.

## Scope

### Core install-script scaffolding (R1-R5)

- **R1**: `install.sh` at TB repo root. Bash. Posix-compatible
  enough that Mac/WSL work later.
- **R2**: `--defaults` flag for non-interactive use.
  Everything else is prompted via walkthrough.
- **R3**: `scripts/generate-lock.sh` — contributor-facing
  lock-file generator. Runs `pip freeze` with OS detection
  and writes `requirements.lock.<os>-<release>` with the
  standard header metadata.
- **R4**: `scripts/smoke-test.sh` — standalone smoke-test
  invocation. Install-time use reuses this logic, operators
  can re-run anytime to verify "is my install still healthy?"
- **R5**: `SUPPORTED_PLATFORMS.md` at TB repo root. Lists
  currently-validated OS/release combinations, with "last
  validated through TB vX.Y" per entry. Initial entry:
  Ubuntu 24.04 LTS.

### Prereq check (R6-R10)

- **R6**: Explicit system-binary check. Required for all
  tracks: `python3` (3.11+), `pip`, `git`, `curl`.
  Required for Track A: `tesseract`, `poppler-utils` (via
  `pdftoppm`), `build-essential` equivalents. Per-OS install
  commands shown on failure (`apt install ...`, `brew install
  ...`, `winget install ...`).
- **R7**: Python version check: 3.11 ≤ version ≤ 3.13.
- **R8**: Disk space check: minimum 30 GB free at install
  target directory. Explicit warning below threshold; prompt
  to proceed or abort.
- **R9**: GPU detection via `nvidia-smi`. Returns driver's
  max-CUDA version. Routes install to Track A or Track B
  accordingly.
- **R10**: Memory check: warn if <32 GB system RAM and
  Track A selected.

### Walkthrough prompts (R11-R16)

Level 3 wizard asks, in order:

- **R11**: Install location (default: current directory
  `.`; prompt accepts any writable directory).
- **R12**: Confirm detected OS + tier assignment. Track
  override allowed ("my GPU isn't detected but I want to
  try Track A anyway" / "I have a GPU but want Track B").
- **R13**: Lock file resolution:
  - If `requirements.lock.<os>-<release>` exists → offer
    to install from it (recommended).
  - If not, list available lock files + offer:
    (a) attempt unlocked install from `requirements.txt`
        (with warning);
    (b) abort.
- **R14**: LLM provider choice: `peft` (Track A only),
  `ollama`, `openai`. Collects provider-specific config
  (OLLAMA_MODEL, OPENAI_API_KEY, etc.) inline.
- **R15**: Admin email prompt (default: `admin@localhost`,
  user encouraged to set a real address).
- **R16**: Optional demo artifacts prompt: "Download the
  math-example demo adapter and seed data? (requires ~500 MB
  download + ~1 min seed time)." Default: Yes.

### Execution phases (R17-R22)

- **R17**: Virtualenv creation in install directory.
- **R18**: Pip install from lock file (or `requirements.txt`
  if user chose unlocked).
- **R19**: Env file creation: copy `.env.example` → `.env`;
  inject walkthrough-collected values (admin email, LLM
  provider, etc.).
- **R20**: Demo seed (if user said yes in R16):
  invokes `scripts/download_gsm8k.py` followed by
  `scripts/prep_math_example_jsonl.py` to produce
  `training-sets/math-example-v1.jsonl` and
  `backend/harnesses/data/math_eval_200.jsonl` locally.
  **No pre-trained adapter is downloaded or seeded.**
  Track A users can proceed to train their own adapter via
  the documented training path. Track B users see the
  training data but cannot train locally; directed to
  `docs/math-example/` writeups to learn what training
  produces without being able to re-run it.
  (Pre-trained-adapter hosting and download is deferred to
  a future story; see "Not in scope".)
- **R21**: First-run start: launch TB service in the
  background, capture stdout, extract first-run admin
  password from the credentials banner, wait for health
  endpoint to respond.
- **R22**: Install manifest write: `install.manifest.json`
  at repo root carrying:
  - TB commit SHA installed
  - Timestamp
  - Detected OS + release
  - Which lock file was used (or "unlocked")
  - Tier (A or B)
  - LLM provider
  - Demo artifacts present (yes/no)

### Post-install smoke test (R23-R27) — Level 3

Runs automatically as the last install step. Reusable via
`scripts/smoke-test.sh`.

- **R23**: Health check: `GET /api/health` → 200.
- **R24**: Admin login round-trip: authenticate with
  first-run admin credentials via `/auth/login`, confirm
  session token comes back, log out.
- **R25**: tbench login round-trip: authenticate with
  `tbench / changeme`, confirm session token, log out.
- **R26**: Chat round-trip (end-to-end): log in as tbench,
  submit a known fixed prompt ("What is 2+2?"), confirm
  non-empty response, log out. Timeout: 60s.
- **R27**: Report structured output of each step pass/fail.

### Failure modes + recovery (R28-R31)

- **R28**: Any failure during R6-R22 writes
  `install.failed.log` carrying:
  - Which step failed
  - Stderr capture
  - Prereq snapshot (what WAS detected)
  - Actionable remediation hint for the specific failure
- **R29**: Install script is re-runnable from a partial-
  failure state: detects existing partial install
  (presence of venv but missing deps, etc.) and offers
  resume vs. clean restart.
- **R30**: Smoke-test failures (R23-R26) do NOT fail the
  install. Install reports success-with-warnings, lists
  which smoke step failed, user can fix config and re-run
  `./scripts/smoke-test.sh` without reinstall.
- **R31**: Every failure message includes:
  (a) What failed, in plain terms;
  (b) The most likely cause;
  (c) A specific command or doc link to try next.

### Documentation updates (R32-R35)

- **R32**: Update `INSTALL.md` to document both paths:
  "Recommended: run `./install.sh`" and "Manual install:
  follow steps below" (existing content preserved).
- **R33**: `docs/contributing-platform-tests.md` — process
  for contributors on untested platforms to validate TB
  and submit a lock file via PR. Scaffolding only; full
  governance (PR acceptance criteria, review workflow)
  is post-launch community work.
- **R34**: `SUPPORTED_PLATFORMS.md` initial content with
  Ubuntu 24.04 LTS entry.
- **R35**: Update `README.md` quick-start section to
  reference `./install.sh` as the primary install path.

## Acceptance criteria

- **AC1**: Fresh Ubuntu 24.04 LTS host with no prior TB
  install: `./install.sh` walks through all prompts without
  manual intervention beyond user responses; completes in
  under 20 minutes (excluding model download time).
- **AC2**: Fresh install produces: working TB service on
  localhost, auto-created admin + tbench users with
  credentials recoverable from stdout + logs/first-run-admin.txt,
  smoke test passes all 4 steps (health, admin login, tbench
  login, chat round-trip).
- **AC3**: `install.manifest.json` written at repo root with
  all R22 fields populated.
- **AC4**: Prereq check failures (deliberately uninstall
  `tesseract` and re-run) produce actionable error messages
  with the specific apt/brew/winget command to resolve.
- **AC5**: `--defaults` flag completes install without any
  prompts, using sensible defaults for every choice.
- **AC6**: `scripts/smoke-test.sh` runs independently after
  install and produces same 4-check pass/fail output.
- **AC7**: Simulated partial failure (kill script mid-install
  at the pip install step) — re-run offers resume option.
- **AC8**: Untested-OS path (manually override OS detection
  to Fedora): install script offers unlocked install with
  explicit warning + proceeds if user accepts.
- **AC9**: `scripts/generate-lock.sh` on the validated
  Ubuntu 24.04 install produces a correctly-formatted
  `requirements.lock.linux-ubuntu-24.04` file with header
  metadata.
- **AC10**: SUPPORTED_PLATFORMS.md lists Ubuntu 24.04 as
  tested; INSTALL.md updated with `./install.sh` primary
  path.

## Not in scope

- Windows install validation (test-plan step 1a; this story
  delivers the scaffolding, test plan validates it).
- Mac install validation (test-plan step 1b; same).
- Docker/container-based install (future story, if ever).
- Pre-trained adapter hosting + download at install time
  (operator deferred 2026-12-05; Track B users get the
  methodology/results documentation instead). Separate
  future story if demand emerges.
- Full governance / review workflow for contributor-submitted
  lock files (post-launch).
- Upgrade workflow (upgrading an existing TB install from
  version X to Y) — separate story.
- Uninstall script (separate story).
- Multi-TB-on-one-host install coordination (separate story;
  pattern already works via distinct install directories but
  isn't documented yet).

## Design notes

### Why bash over Python for the installer

Mixed-endorsement. Bash is more universal on Linux/Mac; Python
is already a required prereq anyway so language dependency
isn't the issue. Choosing bash because:

1. The install script itself can't rely on the virtualenv
   that doesn't exist yet. A Python installer would run
   against system Python, which varies more than bash.
2. Operator inspection: bash scripts are easier to grep
   through to see what will be done. Transparency matters
   for a defensive installer.
3. Windows WSL users already have bash.

Downside: Windows users NOT using WSL hit a dead end. That's
acceptable — WSL is the documented Windows path (per
INSTALL.md); native-Windows is an explicit non-goal.

### Why Level 3 walkthrough as default

Operator framing (2026-12-05): "I want an install script
that walks me through install." The sole tester IS the
first user. Experience that works for the sole tester works
for first public downloaders. Repeat users (and CI) get
`--defaults` to short-circuit.

### Why smoke test at Level 3 (chat round-trip) not Level 1

Also operator framing (2026-12-05): "use a simple test case
for users that install to basically assure the user that
the application is working." A 200 from `/api/health` is
not a meaningful assurance. A successful chat round-trip is.
Worth the ~30-second cost.

### Why per-OS-release lock files, not one lock file

OS-release granularity (Ubuntu 24.04, macOS 14 Sonoma, etc.)
is the realistic validity unit. Single-lock is fictional —
`torch==2.10.0+cu128` only works on CUDA 12.x Linux. Each
platform lock is an honest statement of "this tested"; any
platform without a lock is an honest statement of "untested."

### Why offer unlocked install for untested platforms

Enables contributors to validate TB on their platform
without lock-file infrastructure as a precondition. The
install.sh unlocked path must actually work (not just be
a warning stub). This is confirmed in R13 and Open Q3 of
the prior conversation.

### How this relates to TB-US-105 (GSM8K unship)

TB-US-105 removed GSM8K-derived JSONL from the TB
distribution. The installer's demo-seed step (R20) is
where those files come back into the user's local install:
`scripts/download_gsm8k.py + prep_math_example_jsonl.py`
produce them in the user's working tree via the
TB-US-105-approved workflow. No change to TB-US-105's
stance.

### How this relates to the test plan (projmgmt-side)

TB-US-107 is the SUBJECT of test-plan step 1. Once this
story lands, step 1a (Windows), 1b (Mac), and 1c (Linux)
each run `./install.sh` on their respective hosts and
report outcomes. Gaps found become follow-up stories.

## Related

- TB-US-104 — first-run `tbench` user seeding (consumed by R21)
- TB-US-105 — GSM8K JSONL not shipped (R20 handles optional
  download/seed)
- TB-US-106 — pre-launch scrub (ensures this story ships
  into a clean codebase)
- PM-US-032 — removed hardcoded admin credentials from
  projmgmt (parallel pattern; informs R15)
- projmgmt/docs/launch-readiness/1c-test-plan.md (future) —
  test plan that validates this story on three hosts
