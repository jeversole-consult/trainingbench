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
