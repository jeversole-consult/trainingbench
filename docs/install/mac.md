# Installing TrainingBench on macOS (Apple Silicon)

This is a **prep guide for Mac users on Apple Silicon** (M1 / M2 /
M3 / M4). It walks through getting a Mac environment ready to run
TrainingBench, then hands off to the [Ubuntu walkthrough](linux-ubuntu.md)
starting at Step 3 (clone). Steps 1 and 2 of the Ubuntu walkthrough
assume Linux tooling (`apt`, `curl … | sh`); this prep guide
replaces them with Mac equivalents.

---

## What works on Mac, what doesn't

- **Track B (inference via Ollama) works fully.** Chat, RAG, agent
  configuration, experiments against the eval harness (without
  the adapter-training stages). Everything a day-to-day operator
  needs for using TB with an existing LLM backend.
- **Track A (adapter training with PEFT/QLoRA) does not work.**
  TB's training stack uses `bitsandbytes`, which is CUDA-only.
  Apple's Metal / MPS backend isn't supported by the current
  training path. If you want to train adapters, use a
  Linux-plus-NVIDIA-GPU host; use Mac for inference and
  operational work.

---

## Prerequisites

- **macOS 13 (Ventura) or newer.** Older versions may work but
  are not validated.
- **Apple Silicon** (M1 / M2 / M3 / M4). This guide does not
  cover Intel Macs; the PyTorch wheel story differs there.
- **A user account you want to install under.** Everything
  outside the initial Homebrew setup runs as your normal user
  — no need to create a separate "trainingbench" user. See
  "Where things land" below for what ends up where.
- **Administrator access, used sparingly.** You'll enter your
  Mac password three times at most: once for Xcode Command Line
  Tools, once for the Homebrew installer, and possibly once
  during Ollama's first launch. After those, the install runs
  without `sudo`. Admin access is not used to touch system
  Python or system libraries.
- **Internet connection** for Homebrew downloads, the Ollama
  base model, and Python packages.

---

## Where things land on your Mac

A plain-language map of what ends up where and who owns it.
Useful if you're a Mac novice or a Linux-first engineer. Skip
this section if you already know your way around Homebrew.

### In your home directory (`/Users/<yourname>/`)

Everything TB-related that you'll regularly touch lives here:

- **The TB project directory** you'll create in Step 5 (for
  example, `~/trainingbench` or `~/projects/trainingbench`).
  Owned by you. Contains the git clone, the Python virtualenv
  (inside `./venv/`), the `.env` config, `users.db`, and TB's
  runtime data. Roughly 5-10 GB once the venv is populated
  with PyTorch and friends.
- **`~/.ollama/models/`** — the base model pulled in Step 4.
  `llama3.1:8b` is about 5 GB. Each additional model you pull
  adds similar weight. This is usually the biggest disk draw.
- **`~/Library/LaunchAgents/homebrew.mxcl.ollama.plist`** —
  macOS's auto-start config for the Ollama service. Created
  by `brew services start ollama` in Step 4. Means Ollama
  starts automatically when you log in.
- **`~/Library/Caches/Homebrew/`** — cached brew downloads.
  Reclaimable with `brew cleanup`.

### In Homebrew's install area (`/opt/homebrew/` on Apple Silicon)

Homebrew owns this directory after the initial install. You
don't normally interact with it directly; `brew` commands
manage it on your behalf.

- `/opt/homebrew/bin/python3`, `/opt/homebrew/bin/git`,
  `/opt/homebrew/bin/ollama`, etc. — the binaries you'll
  invoke from your shell.
- `/opt/homebrew/Cellar/<formula>/<version>/` — the actual
  installed packages. `python@3.13` is roughly 100 MB,
  `tesseract` and `poppler` are smaller, `ollama` is around
  200 MB.

On Apple Silicon, Homebrew lives in `/opt/homebrew/`. If
you've seen `/usr/local/` referenced in older Mac guides —
that was Intel-Mac Homebrew's prefix. Apple Silicon moved it
to `/opt/homebrew/` so Apple's own `/usr/local/` stays
pristine.

### What's untouched

- **Other user accounts on this Mac.** All install state is
  under your user or under Homebrew's own directory.
- **The system Python at `/usr/bin/python3`.** TB uses
  Homebrew's Python inside a project-local venv; the system
  Python never gets a `pip install`.
- **System libraries, `/etc`, `/System`.** Mac apps don't
  touch these, and TB follows the same convention.

### Disk footprint, rough

| Component | Size |
|---|---|
| Homebrew + formulae (python, tesseract, poppler, ollama) | ~2 GB |
| TB clone | ~100 MB |
| Python venv (torch, transformers, chromadb, …) | ~5-10 GB |
| Ollama model (`llama3.1:8b`) | ~5 GB |
| **Total realistic first-install** | **~13-18 GB** |

Plan for **25 GB or more** if you want room for a second model
or a second TB project directory later.

---

## macOS vs Linux: practical differences you'll notice

If you're coming from Linux, these are the differences that
actually show up during this install:

- **Services are launchd, not systemd.** `brew services list`
  is your `systemctl status`. `brew services start ollama`
  is your `systemctl start`. There's no `/etc/systemd/`.
- **Install prefix is `/opt/homebrew/` on Apple Silicon**, not
  `/usr/local/`. Add `/opt/homebrew/bin` to your `PATH` ahead
  of system paths (the Homebrew installer prints the exact
  lines to add).
- **User library data lives in `~/Library/`**, not
  `~/.config/` or `~/.local/share/`. Ollama's launchd plist,
  Homebrew's cache, and app-specific state all live there.
- **Filesystem is case-insensitive by default.** Rarely
  matters for Python, but it's worth knowing if you ever
  create files that differ only in case.
- **Admin password prompts are GUI, not terminal.** When
  something needs `sudo` on Mac, you may get a modal dialog
  (Touch ID or password) rather than a terminal password
  prompt. Both work.

---

## Step 1: Install Xcode Command Line Tools

Xcode CLT provides `git` and the compilers Homebrew formulae
need. Open Terminal and run:

```bash
xcode-select --install
```

A dialog appears. Click **Install** and accept the license. The
download takes several minutes.

Verify afterward:

```bash
xcode-select -p
git --version
```

You should see a path like `/Library/Developer/CommandLineTools`
and a git version.

### If `xcode-select -p` errors with "unable to get active developer directory"

The CLT pointer is broken. Common causes: you had the full Xcode
IDE installed and uninstalled, or an earlier CLT install was
interrupted, or the `xcode-select` tool is present but the CLT
files it points at are missing.

Diagnose and recover:

```bash
# Step A: try the simple reset.
sudo xcode-select --reset
xcode-select -p
```

If the error persists:

```bash
# Step B: check whether CLT is actually on disk.
ls -d /Library/Developer/CommandLineTools
```

If **the directory exists**, point xcode-select at it explicitly:

```bash
sudo xcode-select -s /Library/Developer/CommandLineTools
xcode-select -p
git --version
```

If **the directory doesn't exist**, CLT needs to be installed
fresh. Try the GUI installer first:

```bash
xcode-select --install
```

If that prints only a help banner (no dialog, no error), macOS
may have stale package receipts claiming CLT is already
installed. Use the `softwareupdate` CLI instead:

```bash
softwareupdate --list
# Look for an entry titled "Command Line Tools for Xcode-<version>"
sudo softwareupdate --install "Command Line Tools for Xcode-<version>"
```

As a last resort, download the CLT installer manually from
Apple Developer: https://developer.apple.com/download/all/
(requires a free Apple ID). Search "Command Line Tools for
Xcode", download the latest `.dmg`, double-click to install.

After any of these paths succeeds, verify once more:

```bash
xcode-select -p   # should print /Library/Developer/CommandLineTools
git --version     # should print a git version
```

---

## Step 2: Install Homebrew

Skip this step if `brew --version` already works.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

The installer prompts for your macOS password (sudo). On Apple
Silicon, Homebrew installs into `/opt/homebrew`.

### ⚠️ Do not skip the "Next steps" block

When the installer finishes, it prints a "Next steps:" section
with **three commands you must run manually** to put `brew` on
your `PATH`. They look like:

```bash
echo >> /Users/<yourname>/.zprofile
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> /Users/<yourname>/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Copy the exact lines from your installer output (your username
will be filled in) and run them. Without this step, `brew` is
installed but your shell can't find it — every brew command
afterward will fail with "command not found." This is the
single easiest step to miss on a Mac install.

Verify once the Next-steps commands have run:

```bash
brew --version
```

You should see a version number. If instead you get
"command not found," the PATH update didn't take. Re-run the
`eval` line and confirm your `~/.zprofile` contains the
`brew shellenv` line.

---

## Step 3: Install TrainingBench prereqs via Homebrew

Install Python 3.13, OCR / PDF tools:

```bash
brew install python@3.13 tesseract poppler
```

Now the **single most annoying moment of the Mac install.**

### ⚠️ Python on Mac has a surprise: `python3` is still macOS's old one

After `brew install python@3.13` finishes, type:

```bash
which python3
python3 --version
```

You'll almost certainly see `/usr/bin/python3` and `Python 3.9.6`
(or similar). Not what you installed. The Python 3.13 you just
installed with brew is at `/opt/homebrew/opt/python@3.13/bin/python3.13`
— note the explicit **3.13** suffix — not a plain `python3`.

Reason: `python@3.13` is a **keg-only** Homebrew formula. It
installs only versioned binaries (`python3.13`, `pip3.13`,
`pydoc3.13`, …) and deliberately does NOT create an unversioned
`python3` symlink. Your system's ancient Python at `/usr/bin/python3`
keeps winning the PATH lookup for the bare name `python3`.

If you leave it this way, TB's `./install.sh` in Step 6 will
create its virtualenv against Python 3.9 — too old for TB (which
wants 3.11, 3.12, or 3.13). You need the symlink.

### Fix: two manual symlinks

```bash
ln -sf /opt/homebrew/opt/python@3.13/bin/python3.13 /opt/homebrew/bin/python3
ln -sf /opt/homebrew/opt/python@3.13/bin/pip3.13 /opt/homebrew/bin/pip3
hash -r
which python3
python3 --version
```

Expected: `which python3` returns `/opt/homebrew/bin/python3`.
`python3 --version` returns `Python 3.13.x`. `hash -r` clears
zsh's command cache; without it, zsh may keep returning the old
path for a while.

### Why not `brew install python`?

You might see advice to run `brew install python` (no `@` suffix)
— that formula DOES create the unversioned `python3` symlink
automatically. The catch: it installs whichever Python the current
Homebrew release considers "the default," which is usually the
latest. As of 2026-12 that's **Python 3.15**, which is newer than
TrainingBench's verified range (3.11–3.13). Torch and bitsandbytes
wheels for 3.15 aren't yet on PyPI, so the venv's `pip install`
in Step 6 can fail on compile errors.

**Stick with explicit `python@3.13` + the manual symlinks above.**
Predictable, version-pinned, and matches the Ubuntu walkthrough's
verified Python range.

### If you already ran `brew install python` and got 3.15

Recover back to 3.13:

```bash
brew unlink python@3.15        # remove the 3.15 unversioned symlink
# The following lines re-create the 3.13 unversioned symlinks.
# brew link --force on a keg-only formula is unreliable; the manual
# symlink is the dependable path:
ln -sf /opt/homebrew/opt/python@3.13/bin/python3.13 /opt/homebrew/bin/python3
ln -sf /opt/homebrew/opt/python@3.13/bin/pip3.13 /opt/homebrew/bin/pip3
hash -r
python3 --version              # should now say 3.13.x
```

### Verify tesseract and poppler

```bash
tesseract --version   # should print a version number
pdftoppm -v           # should print poppler version
```

---

## Step 4: Install Ollama and pull the base model

Ollama is the default first-run LLM backend for TrainingBench.
On Apple Silicon it runs natively, no Rosetta needed.

```bash
brew install ollama
brew services start ollama
```

`brew services start` registers Ollama as a launchd service so
it survives reboots. Verify it's up:

```bash
curl http://localhost:11434/api/tags
```

Expected: a JSON body (empty `models` array at first).

Pull the default base model:

```bash
ollama pull llama3.1:8b
```

This is ~5 GB and takes several minutes on typical home
bandwidth. Verify once done:

```bash
curl http://localhost:11434/api/tags
```

You should see `llama3.1:8b` listed in the JSON response.

---

## Step 5: Continue with the Ubuntu walkthrough

Your Mac is now ready to run `./install.sh`. From here, follow
[linux-ubuntu.md](linux-ubuntu.md) starting at **Step 3: Clone
TrainingBench**:

- **Step 3**: Clone TrainingBench into a project directory
- **Step 4**: Create a virtualenv and install Python dependencies
  (skip Step 4a — the CUDA/torch note — which applies only to
  GPU installs)
- **Step 5**: Configure the environment (set
  `LLM_PROVIDER=ollama`)
- **Step 6**: Start the backend
- **Step 7**: Verify the install end-to-end

---

## Mac-specific notes while following the Ubuntu walkthrough

- **`--host 127.0.0.1` is fine.** Mac doesn't have WSL's cross-
  VM networking quirk; localhost works for browser access from
  the same Mac. The `install.sh` completion message recommends
  `127.0.0.1`.

- **No CUDA step.** Step 4a (the CUDA/torch note) is Linux-GPU-specific.
  On Mac you skip it; the default `torch` wheel installs
  correctly for Apple Silicon. Confirm after install:

  ```bash
  venv/bin/python -c "import torch; print(torch.backends.mps.is_available())"
  ```

  Returns `True` on Apple Silicon. TB's inference path doesn't
  currently use MPS, but PyTorch is installed correctly.

- **Set `LLM_PROVIDER=ollama`** when `install.sh` asks for a
  backend. The `peft` option won't work for inference without a
  trained adapter you can't train on Mac anyway.

- **Keep two terminals.** Step 6's uvicorn command runs long. Open a second Terminal tab (`Cmd-T`) for anything
  else. Don't `Ctrl-C` the server unless you want to stop it.

- **Ollama runs in the background.** `brew services start
  ollama` is one-time setup. Future reboots launch it
  automatically. Check status any time with
  `brew services list`.

---

## When something goes wrong

| Symptom | Likely cause | Fix |
|---|---|---|
| `install.sh` aborts with "sudo apt install ..." message | Prereq missing; the error text is Ubuntu-specific | The specific package name in the message maps to a brew formula. For `python3-pip` / `python3-venv` → already in `python@3.13`; re-run Step 3. For `tesseract-ocr` → `brew install tesseract`. For `poppler-utils` → `brew install poppler`. |
| `pip install` fails on `bitsandbytes` | Mac doesn't have CUDA; the wheel install fails | **Should not happen as of TB-US-130** — `install.sh` filters `bitsandbytes` from the install list on Darwin automatically. If you still hit this, verify your `./install.sh` is from a current pull (the OS detection block should include a `Darwin)` branch). |
| `curl http://localhost:11434/api/tags` fails | Ollama service not running | `brew services start ollama` and recheck. |
| Browser can't reach `localhost:8005` after uvicorn starts | Another process holding the port, or uvicorn bound to wrong interface | `lsof -iTCP:8005 -sTCP:LISTEN` shows the holder. If nothing there, confirm uvicorn log shows `Uvicorn running on http://127.0.0.1:8005`. |
| `python3` points at macOS system Python (3.9 or similar) | brew's Python not on PATH ahead of system | Follow brew's post-install PATH hint; `which python3` should show `/opt/homebrew/bin/python3`. |

Everything else is Linux-generic — see the Ubuntu walkthrough's
own troubleshooting table.
