# TB-US-130: install.sh supports macOS (Track B only)

**Status**: Completed
**Created**: 2026-12-17
**Completed**: 2026-12-17 (initial); 2026-12-17 (first-run timeout amendment)
**Author**: Jesse Eversole
**Commit hash(es)**: (filled on commit)

## Amendment (2026-12-17): first-run timeout

Operator's Mac install got past OS check + pip install (bitsandbytes
filtered correctly) but failed at first-run with "Service did not
come up in 30s." Manual uvicorn launch showed the backend is
healthy — the issue was the 30s wait window being too short on a
fresh install.

Root cause: on first boot, TB downloads the HuggingFace embedding
model `all-MiniLM-L6-v2` (~85 MB). On typical home bandwidth the
download + model-reconstruction + tokenizer-file fetches push the
"Uvicorn running" message past the 30s window. Subsequent boots
are fast (model is cached under `~/.cache/huggingface/`), but the
install-time first-boot is exactly when the model isn't cached.

install.sh changes:
- Replaced the hardcoded 30s wait loop with
  `FIRSTRUN_TIMEOUT_S="${TB_FIRSTRUN_TIMEOUT_S:-180}"` — 6x the
  prior default, env-overridable for slow connections.
- "Waiting for service to come up" message now names the timeout
  and the embedding-model-download reason so the operator isn't
  staring at a silent bar.
- Failure hint now tells the operator about `TB_FIRSTRUN_TIMEOUT_S`
  for a retry with longer window.

Not tied to Darwin: affects any fresh install on any OS; happens
to surface first on this Mac dress-rehearsal because the operator
had never done a Mac install (no HF cache).

## Amendment (2026-12-17): macOS realpath --relative-to

Mac install completed end-to-end — Install complete, smoke test
passed. But the final "To start TrainingBench" hint rendered
with a broken path:

```
realpath: illegal option -- -
usage: realpath [-q] [path ...]
  /bin/python -m uvicorn ...
```

Root cause: `realpath --relative-to=X Y` is a GNU coreutils
extension. macOS ships BSD `realpath` which doesn't support
`--relative-to`; the command errors to stderr and substitutes
nothing, producing the malformed `/bin/python ...` line.

install.sh change:
- Replaced the GNU-specific `realpath --relative-to` call with
  `python3 -c "import os,sys; print(os.path.relpath(sys.argv[1],
  sys.argv[2]))"` — portable across Linux (GNU and BSD toolchains)
  and macOS without a coreutils dep.

Cosmetic fix only — the install completed correctly; this bug
only affected the printed "how to start the service" command.

## Resolution

### install.sh patches

- **OS detection block**: replaced the hard `uname !=
  Linux` die with a case statement. Linux keeps the
  existing os-release / Ubuntu-warn flow. Darwin logs
  the macOS version via `sw_vers` and prints a Track B
  note. Anything else dies with a pointer to
  docs/install/.
- **`TB_OS` global** + **`hint_for()` helper**: prereq
  hints (`need_bin` calls, venv missing message, OCR
  warn lines) now pick an OS-appropriate install
  suggestion (apt vs brew).
- **GPU detection**: Darwin branch at the top forces
  `TRACK="B"` without probing nvidia-smi — avoids any
  Mac-side false positives and makes the Mac flow
  explicit.
- **Memory check**: Darwin branch reads `sysctl -n
  hw.memsize` so Mac installs get a RAM line instead of
  silently skipping the /proc/meminfo check.
- **pip install**: on Darwin, filter `bitsandbytes` out
  of `requirements.txt` into a temp file before passing
  to pip. Comment names TB-US-130 and the rationale.
  requirements.txt stays OS-neutral.
- **File-header comment**: Compatibility block now lists
  Linux, macOS (Track B only), and Windows-via-WSL2
  with pointers to the matching platform docs.

### Supporting changes

- `backend/version.py`: `0.0.1` → `0.0.2`, build date
  `2026-12-17` (TB-US-122 patch-bump for runtime
  behavior change).
- `docs/install/mac.md`: troubleshooting-table row for
  `bitsandbytes` pip-install failure now says "should
  not happen as of TB-US-130" with recovery hint if the
  user is running a pre-TB-US-130 install.sh.

### AC verification pending operator Mac re-run

AC1-AC4 (Mac OS check, Track B auto-select, pip install
succeeds, first-boot + smoke test green) require the
operator to re-pull on the MacBook and re-run
`./install.sh`. Story lands as Completed on the code
side; operator result becomes the empirical verification
that would otherwise warrant an amendment if anything
needs walking back.

AC5: `grep __version__ backend/version.py` → `0.0.2`. ✓
AC6: Linux branch of install.sh is byte-for-byte the
original logic inside the `Linux)` case arm; no
behavioral drift. Linux installs continue to see the
pre-TB-US-130 output and flow.
AC7: Scrub pre-flight to run before commit.

**Source**: Operator hit this during Mac dress-rehearsal
on 2026-12-17:

```
./install.sh
...
==> Prereq checks
  ✗ TrainingBench Phase A install supports Linux only (detected Darwin).
Install failed.
```

TB-US-107 Phase A scoped install.sh to Linux. TB-US-125
added a Mac prep doc that implicitly promised install.sh
would work after the Mac-side prereqs were in place. Doc
and reality diverged.

## Story

As a Mac user following `docs/install/mac.md` to its
hand-off at Step 5 (clone → `./install.sh`), I want
`./install.sh` to run end-to-end on macOS — install the
Python dependencies compatible with Apple Silicon, skip
CUDA-only stacks that don't build on Mac, and bring up
the backend for smoke testing. Track B workflow only
(no adapter training).

## Background

### What install.sh does today

TB-US-107 Phase A delivered a Linux-only installer:
prereq checks (Python, pip, git, curl, OCR tools),
NVIDIA GPU detection → Track selection, venv creation,
pip install of `requirements.txt`, `.env` configuration,
first-boot smoke test, manifest write.

The hard gate is a `uname != Linux` check at the top
that `die`s on anything else. There are also several
Linux-specific details downstream:

- Prereq hints say "On Ubuntu: sudo apt install X"
  which is confusing on Mac.
- Memory check reads `/proc/meminfo` (Linux-only); fails
  silently on Mac — not blocking, but no RAM info.
- Track-A-CUDA-12 torch-wheel branch is gated on
  `$TRACK == "A"` so it already skips on Mac correctly.
- `pip install -r requirements.txt` will fail on
  `bitsandbytes` — CUDA-only, no Apple Silicon wheel.

### Mac constraints

- Track A (adapter training) doesn't work on Mac:
  `bitsandbytes` doesn't support Apple's Metal stack.
- Track B (Ollama-backed inference) works fully if the
  CUDA-only deps are filtered from the pip install.
- Everything downstream of the pip install is
  OS-neutral: `.env` is a plain-text config, uvicorn
  runs the same, smoke-test.sh exercises HTTP endpoints.

## Scope

- **R1**: `install.sh` — replace the hard
  `uname != Linux` bail with a case statement:
  - Linux → existing Ubuntu-focused flow.
  - Darwin → log OS version, note Track B only, force
    `TRACK="B"`, continue.
  - Anything else → `die` with a pointer to the
    install docs.
- **R2**: `install.sh` — prereq hints in `need_bin`
  calls and the OCR warn lines become OS-aware
  ("On Ubuntu: sudo apt install X" on Linux; "On macOS:
  brew install X (see docs/install/mac.md)" on Darwin).
- **R3**: `install.sh` — on Darwin, filter
  `bitsandbytes` (and any similar CUDA-only lines) out of
  `requirements.txt` before passing to pip. Write the
  filtered list to a temp file; use it for the pip call.
- **R4**: `install.sh` — on Darwin, read system memory
  via `sysctl hw.memsize` so the RAM check isn't silent.
- **R5**: Update `install.sh`'s file-header comment to
  reflect Mac support (currently reads "Mac/Windows:
  deferred to a later phase").
- **R6**: `docs/install/mac.md` — remove the
  "TODO flag doesn't exist yet" line from the
  troubleshooting table's `bitsandbytes` row; replace
  with accurate "install.sh filters bitsandbytes
  automatically on Darwin" text.
- **R7**: Version bump per TB-US-122: this is a runtime
  change (installer behavior), patch bump to 0.0.2.

## Acceptance criteria

- **AC1**: Running `./install.sh` on macOS (Apple
  Silicon) does NOT bail at the OS check.
- **AC2**: On macOS, install.sh selects Track B
  automatically; no GPU-detection false positives.
- **AC3**: On macOS, `pip install` of the filtered
  requirements completes without `bitsandbytes` wheel
  errors.
- **AC4**: On macOS, the first-boot uvicorn step comes
  up and the smoke test passes (same four checks as on
  Linux: `/version`, admin login, tbench login, chat
  round-trip against Ollama).
- **AC5**: `backend/version.py` reads `0.0.2` after
  this commit.
- **AC6**: Linux install path unchanged — regression
  test by re-reading install.sh's Linux branch and
  confirming no behavioral drift.
- **AC7**: Scrub pre-flight clean.

## Not in scope

- Track A on Mac. `bitsandbytes` upstream would have to
  support MPS/Metal first; that's an ecosystem issue.
- Intel Mac. This story targets Apple Silicon. Intel
  wheels for `torch` may need different index logic;
  can be a separate story if demand arises.
- Native GPU acceleration on Mac via PyTorch MPS. TB's
  inference path uses Ollama rather than PyTorch
  directly; MPS support isn't a near-term win.
- Automating `brew install` of system prereqs from
  inside install.sh. Current approach keeps the Mac doc
  responsible for brew-side prep; install.sh takes over
  at the Python-env layer.
- A Mac-specific smoke test. Existing smoke-test.sh
  works against the same endpoints regardless of OS.

## Design notes

### Why filter bitsandbytes, not patch requirements.txt

requirements.txt is the shared source of truth for all
installs; adding `; platform_system != 'Darwin'` markers
to individual lines would work but spreads Mac-aware
logic through the dependency file. Filtering at
install-time keeps requirements.txt OS-neutral (a Linux
install sees the same file it always has) and keeps all
OS-conditional logic in install.sh where the maintainer
is already looking for platform differences.

### Why in-place TRACK="B" instead of removing Track A detection

The existing Track A/B detection block already falls
through to Track B when nvidia-smi is absent (which it
is on Mac). Setting `TRACK="B"` explicitly in the
Darwin branch is belt-and-suspenders — guards against
edge cases where a Mac might have some nvidia-smi-like
binary from an unrelated install.

### Why patch-bump, not minor

Per TB-US-122's pre-launch convention: PATCH for bug
fixes / small runtime changes, MINOR for feature-grade
work. Making install.sh Mac-compatible is substantive
but still a scoped platform-addition, not a new feature
users consume. Patch bump.

## Related

- Unblocks TB-US-125 (Mac install doc) — the doc was
  blocked by install.sh's Linux-only check.
- Pattern-mate: TB-US-107 (original Linux installer).
  Phase A was deliberately Linux-first; this story
  broadens the platform scope.
- Depends on `backend/version.py` convention from
  TB-US-122.
