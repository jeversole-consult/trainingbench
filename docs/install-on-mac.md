# Installing TrainingBench on macOS (Apple Silicon)

This is a **prep guide for Mac users on Apple Silicon** (M1 / M2 /
M3 / M4). It walks through getting a Mac environment ready to run
TrainingBench, then hands off to the main [INSTALL.md](../INSTALL.md)
walkthrough starting at Step 3 (clone). Steps 1 and 2 of INSTALL.md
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
- **Administrator access** (first-time Homebrew install needs
  `sudo`).
- **Internet connection** for Homebrew downloads, the Ollama
  base model (~5 GB), and Python packages (several GB).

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

---

## Step 2: Install Homebrew

Skip this step if `brew --version` already works.

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

The installer prompts for your macOS password (sudo). On Apple
Silicon, Homebrew installs into `/opt/homebrew`. The installer
prints the shell commands needed to add brew to your `PATH` —
copy and run those (they're usually two `echo` lines appended
to `~/.zprofile`, followed by `eval` of `brew shellenv`).

Verify:

```bash
brew --version
```

---

## Step 3: Install TrainingBench prereqs via Homebrew

Install Python 3.13, OCR / PDF tools:

```bash
brew install python@3.13 tesseract poppler
```

`python@3.13` installs Python 3.13 with `pip` and the `venv`
module bundled — no separate packages needed on Mac (unlike
Ubuntu where `python3-venv` and `python3-pip` are split out).

Verify Python is reachable:

```bash
python3 --version
```

You should see `Python 3.13.x`. If you see an older version
(3.10 or earlier), add Homebrew's Python to your PATH ahead of
the system Python — brew's install step prints the exact line
to add to your shell profile.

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

## Step 5: Continue with INSTALL.md

Your Mac is now ready to run `./install.sh`. From here, follow
[INSTALL.md](../INSTALL.md) starting at **Step 3: Clone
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

## Mac-specific notes while following INSTALL.md

- **`--host 127.0.0.1` is fine.** Mac doesn't have WSL's cross-
  VM networking quirk; localhost works for browser access from
  the same Mac. The `install.sh` completion message recommends
  `127.0.0.1`.

- **No CUDA step.** INSTALL.md Step 4a is Linux-GPU-specific.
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

- **Keep two terminals.** INSTALL.md Step 6's uvicorn command
  runs long. Open a second Terminal tab (`Cmd-T`) for anything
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
| `pip install` fails on `bitsandbytes` | Mac doesn't have CUDA; the wheel install fails | Expected on Mac. The failure doesn't block the install — TB will run Track B without adapter training. If install.sh aborts hard on this, re-run with `--skip-adapter-stack` (TODO: flag doesn't exist yet; file an issue) or edit `requirements.txt` to make `bitsandbytes` optional. |
| `curl http://localhost:11434/api/tags` fails | Ollama service not running | `brew services start ollama` and recheck. |
| Browser can't reach `localhost:8005` after uvicorn starts | Another process holding the port, or uvicorn bound to wrong interface | `lsof -iTCP:8005 -sTCP:LISTEN` shows the holder. If nothing there, confirm uvicorn log shows `Uvicorn running on http://127.0.0.1:8005`. |
| `python3` points at macOS system Python (3.9 or similar) | brew's Python not on PATH ahead of system | Follow brew's post-install PATH hint; `which python3` should show `/opt/homebrew/bin/python3`. |

Everything else is Linux-generic — see INSTALL.md's own
troubleshooting table.
