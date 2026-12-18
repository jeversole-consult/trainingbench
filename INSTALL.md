# Installing TrainingBench

TrainingBench ships as a local web application. The install is
CLI-driven; the web UI comes alive after you start the backend
(Step 6 of your platform's walkthrough) and open a browser to
`http://localhost:8005`.

## Pick your platform

| Your environment | Walkthrough |
|---|---|
| **Linux (Ubuntu or Debian)** | [docs/install/linux-ubuntu.md](docs/install/linux-ubuntu.md) |
| **Windows (via WSL2 Ubuntu)** | [docs/install/windows-wsl2.md](docs/install/windows-wsl2.md) |
| **macOS (Apple Silicon)** | [docs/install/mac.md](docs/install/mac.md) |

**Not yet validated**: Fedora, Arch, openSUSE, other non-Debian
Linux distros; macOS on Intel; Windows direct without WSL2. The
install path for those may work by adapting the Ubuntu
walkthrough's Step 1 to your package manager, but it isn't tested
end-to-end.

## Two tracks

Each walkthrough selects your install tier:

- **Track A — GPU-equipped install.** You can train PEFT
  adapters locally. Requires an NVIDIA GPU (≥16 GB VRAM
  recommended) with CUDA. The full workflow — ingest documents,
  train adapters, run experiments comparing agent configurations
  — is available.
- **Track B — CPU-only install.** Everything except adapter
  training works. Uses Ollama for inference against the base
  model. The agent-model and measurement workflow are fully
  accessible; adapter stages are disabled.

Track A is Linux-only (CUDA requirement). Mac and WSL2 run
Track B only.

## What the install looks like

Every platform walks the same seven-step shape, with Step 1 (and
Step 2 on some platforms) replaced by platform-specific prep:

1. Install system prerequisites (package manager varies by OS).
2. Install Ollama + pull the base model.
3. Clone TrainingBench.
4. Create a virtualenv and install Python dependencies.
5. Configure the environment (`.env`).
6. Start the backend.
7. Verify the install end-to-end.

The `./install.sh` script in the repo handles Steps 4-7
automatically (with a prereq-check that fires at the top). Your
platform's walkthrough covers Steps 1-3 for your OS, then hands
off to `./install.sh` or walks the shared steps manually.

## Install footprint: local vs shared

TrainingBench's install splits across three layers. What grows
inside the project directory, what sits in your user caches,
and what's system-wide. Important for disk planning, multi-
install scenarios, and knowing what a clean uninstall actually
reclaims.

### Local to the project (inside your `tb-*/` directory)

- `venv/` — Python virtualenv, ~5-10 GB once pip installs
  complete.
- `.env` — your configuration.
- `users.db`, `sessions.db`, `trainingbench.db` — SQLite
  databases.
- `backend/db/.secrets` — auto-generated SECRET_KEY /
  PASSWORD_SALT, chmod 600.
- `logs/` — install logs, query logs, audit logs.
- `rag-seeds/`, `training-sets/` — bundled seed content (ships
  with the repo).
- Per-agent vector stores, trained PEFT adapter files (Track A).

A second TB project directory on the same machine gets its own
complete copy of all of this.

### Global to your user (`$HOME/...`)

- **HuggingFace cache** at `~/.cache/huggingface/`. The embedding
  model (`all-MiniLM-L6-v2`, ~85 MB) downloads here on first TB
  boot. Track A training downloads the base model (~16 GB for
  `Llama-3.1-8B-Instruct`) here on first training run. Shared
  across installs under this user; survives project-directory
  removal.
- **pip / torch caches** at `~/.cache/pip/` and `~/.cache/torch/`.
  Saves bandwidth on subsequent installs.
- **Ollama models on Mac** at `~/.ollama/models/` — `brew install
  ollama` runs the service as a launchd user agent under your
  account, so models are per-user. (See "Global to the machine"
  for the Linux story.)

### Global to the machine (system-wide)

- **Ollama binary** at `/usr/local/bin/ollama` (Linux) or
  `/opt/homebrew/bin/ollama` (Mac). Background service: a
  systemd unit on Linux (running as the `ollama` system user),
  a launchd agent on Mac.
- **Ollama models on Linux** at `/usr/share/ollama/.ollama/models/`,
  owned by the `ollama` system user. Shared across ALL users
  on the box, not just TB installs under one user. `ollama pull
  llama3.1:8b` writes here; `ollama rm llama3.1:8b` reclaims.
- **apt- / brew-installed packages** (tesseract, poppler, git,
  zstd, etc.).
- **NVIDIA driver + CUDA runtime** (Track A only).

### Implications worth knowing up front

- **A second TB install re-uses what's already cached.** Second
  install = full fresh `venv/` + databases + logs, but no
  re-download of the Ollama model, the HF embedding model, or
  (for Track A) the base model.
- **Deleting the project directory does not reclaim model
  caches.** For a truly clean uninstall: `ollama rm
  llama3.1:8b` (works on either platform), then manually clear
  the relevant entries in `~/.cache/huggingface/`. Otherwise
  those caches persist for future installs.
- **On headless GPU servers**, the Track A base-model download
  (~16 GB) lives in `~/.cache/huggingface/` — plan disk for your
  user's `$HOME` partition, not just the project partition.

### Detailed map

For the full component-by-component reference — every
binary, cache, database, and config file, with Linux and
Mac paths side-by-side — see
[docs/install/footprint-map.md](docs/install/footprint-map.md).
It's a lookup table; scan it when you need to know "where
does X live on platform Y?" without re-reading prose.

## Headless-server access

If you're installing on a server without a desktop environment
(common for Track A GPU servers), decide up front how you'll
reach the web UI in Step 6. Three options:

- **Local browser on the server's GUI console** — simplest if
  the server has a desktop.
- **SSH tunnel from your workstation**:
  `ssh -L 8005:localhost:8005 user@server`
- **Reverse proxy** (nginx, Cloudflare Tunnel, etc.) — your
  own infrastructure.

Pick the one that fits your setup. The walkthroughs assume you'll
be reaching `http://localhost:8005` from somewhere.

## First-run credentials

After the install, log in with:

- **`admin / changeme`** — super user; forced password change on
  first login.
- **`tbench / changeme`** — chat user; forced password change on
  first login.

Both are seeded automatically; no manual account creation is
needed.

## Where to find more

- **Troubleshooting**: each platform walkthrough has a
  Troubleshooting section for OS-specific gotchas; the Ubuntu
  walkthrough has the fullest generic table.
- **Env-var reference**: `.env.example` in the repo lists every
  configurable variable with comments.
- **Development methodology**: this project is story-driven —
  see [docs/project-management/methodology.md](docs/project-management/methodology.md)
  for how stories work and how to engage.
