# Install Footprint Map

A reference of what every TrainingBench-related component is
and where it lives on disk, across three scope levels:

- **Machine-global** — one copy per machine, shared by every
  user and every TB install.
- **User-global** — one copy per OS user, shared across that
  user's TB installs.
- **Project-local** — one copy per TB project directory.

For the prose summary of this partition, see
[INSTALL.md § Install footprint](../../INSTALL.md).

Windows-WSL2 installs follow the Linux paths. Apple Silicon is
the reference for Mac; Intel Mac is not covered.

---

## At-a-glance tree

```
MACHINE GLOBAL
  Linux:
    /usr/local/bin/ollama                   Ollama binary
    /etc/systemd/system/ollama.service      Ollama service (runs as `ollama` user)
    /usr/share/ollama/.ollama/models/       Ollama models (ALL users share)
    /usr/bin/python3                        system Python (venv parent)
    apt packages                            tesseract, poppler, git, zstd, ...
    NVIDIA driver + CUDA                    Track A only
  Mac (Apple Silicon):
    /opt/homebrew/bin/ollama                Ollama binary
    /opt/homebrew/opt/python@3.13/          brew Python (venv parent)
    /Library/Developer/CommandLineTools/    Xcode CLT (git + compilers)
    /opt/homebrew/                          Homebrew install root
    brew formulae (tesseract, poppler, …)   via /opt/homebrew/Cellar/

USER GLOBAL   ($HOME/...)
  ~/.cache/huggingface/                     HF model cache  [all platforms]
    all-MiniLM-L6-v2/                         embedding, ~85 MB (first TB boot)
    Llama-3.1-8B-Instruct/                    base model, ~16 GB (first Track A train)
  ~/.cache/pip/                             pip wheel cache [all platforms]
  ~/.cache/torch/                           torch cache     [all platforms]
  ~/.ollama/models/                         Ollama models   [Mac only; brew runs
                                                             per-user]
  ~/Library/LaunchAgents/
    homebrew.mxcl.ollama.plist              Ollama launchd agent [Mac only]

PROJECT LOCAL   (inside your tb-*/ clone)
  venv/                                     Python virtualenv (~5-10 GB)
  .env                                      configuration
  users.db                                  SQLite: admin + tbench accounts
  sessions.db                               SQLite: auth sessions
  trainingbench.db                          SQLite: agents + versions + experiments
  backend/db/.secrets                       SECRET_KEY + PASSWORD_SALT (chmod 600)
  app_settings.json                         runtime-modifiable settings
  logs/
    install.log                             install.sh output
    install-firstrun.stdout                 first-boot banner (ADMIN CREDENTIALS)
    query logs, audit logs
  rag-seeds/                                ships with repo; math-example demo
  training-sets/                            ships with repo
  chroma_db/                                legacy pre-agent vector store
  agents/<name>/...                         per-agent vector + config
  training/math/outputs/...                 Track A PEFT adapter weights
  install.manifest.json                     install metadata (version, tier, SHA)
```

---

## Machine-global: detail

One copy per machine; survives user deletion, affects every user and every TB install.

| Component | Linux path | Mac (Apple Silicon) path | Notes |
|---|---|---|---|
| Ollama binary | `/usr/local/bin/ollama` | `/opt/homebrew/bin/ollama` | One binary serves every user + every TB install |
| Ollama service | `/etc/systemd/system/ollama.service` (system-wide; runs as the `ollama` user) | launchd user agent at `~/Library/LaunchAgents/homebrew.mxcl.ollama.plist` (per-user) | Linux: system service. Mac: per-user agent — the Mac Ollama is actually in User-global, not Machine-global |
| Ollama models | `/usr/share/ollama/.ollama/models/` (owned by `ollama` user; shared across ALL OS users) | N/A here (see User-global for Mac) | Big difference: Linux shares models across every user on the box |
| System Python | `/usr/bin/python3` (system package: Ubuntu 24.04 ships 3.12) | `/opt/homebrew/opt/python@3.13/bin/python3.13` (brew-managed) | TB uses this as the parent for its project-local venv |
| apt / brew packages | `tesseract-ocr`, `poppler-utils`, `git`, `zstd`, `build-essential`, `python3-pip`, `python3-venv` | `tesseract`, `poppler`, `git` (via Xcode CLT) | System-wide installs |
| NVIDIA driver + CUDA runtime | kernel module via apt; `nvidia-smi` on PATH | N/A | Track A only; Linux-only |
| Xcode CLT | N/A | `/Library/Developer/CommandLineTools/` | Mac only; provides `git` + compilers used by brew formulae |
| Homebrew root | N/A | `/opt/homebrew/` | Mac only; Homebrew owns this directory after initial install |

---

## User-global: detail

One copy per OS user; shared across that user's TB installs. Survives project-directory removal.

| Component | Path | Platforms | Notes |
|---|---|---|---|
| HuggingFace model cache | `~/.cache/huggingface/` | all | Embedding model `all-MiniLM-L6-v2` (~85 MB) downloads here on first TB boot. Track A training downloads the base model (`Llama-3.1-8B-Instruct`, ~16 GB) here on first training run. |
| pip wheel cache | `~/.cache/pip/` | all | Speeds up subsequent venv creation |
| torch cache | `~/.cache/torch/` | all | torch's own download cache |
| Ollama models (Mac) | `~/.ollama/models/` | Mac only | Per-user because `brew services start ollama` runs under a launchd user agent. Linux's standard installer puts models in the Machine-global location instead. |
| Ollama launchd agent (Mac) | `~/Library/LaunchAgents/homebrew.mxcl.ollama.plist` | Mac only | Auto-starts Ollama on login |

---

## Project-local: detail

One copy per TB project directory. A second TB clone on the same user gets a complete fresh set.

| Component | Path (relative to project root) | Notes |
|---|---|---|
| Python virtualenv | `venv/` | ~5-10 GB once `pip install -r requirements.txt` completes |
| Configuration | `.env` | Secrets + feature flags; not committed |
| User accounts | `users.db` | SQLite; seeded with `admin` and `tbench` on first run |
| Sessions | `sessions.db` | SQLite; auth sessions, login tracking |
| App DB | `trainingbench.db` | SQLite; agents, versions, experiments, components |
| Signing secrets | `backend/db/.secrets` | chmod 600; SECRET_KEY + PASSWORD_SALT, auto-generated on first boot |
| App settings | `app_settings.json` | Runtime-modifiable settings |
| Install log | `logs/install.log` | `install.sh` output; includes the first-boot stdout |
| First-run banner | `logs/install-firstrun.stdout` | Captured during install.sh's first-boot step; shows the admin / changeme banner |
| Query + audit logs | `logs/` (various files) | Runtime logs; rotate as needed |
| RAG seed content | `rag-seeds/` | Ships with the repo; math-example demo |
| Training sets | `training-sets/` | Ships with the repo |
| Legacy vector store | `chroma_db/` | Pre-agent vector store; may be empty on new installs |
| Per-agent vector stores | `agents/<name>/...` (varies) | Per-agent configuration + vector collections |
| Trained adapters | `training/math/outputs/<run>/...` (varies) | Track A only; LoRA/QLoRA weight files from PEFT runs |
| Install manifest | `install.manifest.json` | Written by `install.sh` on success; version, tier, source SHA, timestamp |

---

## When to reach for this map

- **Clean uninstall**: removing the project directory doesn't
  reclaim model caches. Use this map to find
  `~/.cache/huggingface/`, `~/.ollama/models/` (Mac) or
  `/usr/share/ollama/.ollama/models/` (Linux) for a truly
  clean teardown. The platform-neutral `ollama rm
  llama3.1:8b` is the easiest way to drop the Ollama model
  on either platform.
- **Second-install planning**: components in User-global and
  Machine-global are reused across your second TB install.
  You pay the cost once; subsequent installs are mostly
  venv-create + db-seed + first-boot.
- **Headless-server disk planning**: Track A base models
  (~16 GB) land in `~/.cache/huggingface/` — allocate for
  your `$HOME` partition, not just your project partition.
- **Multi-user machine**: on Linux, every user shares the
  Ollama model directory. On Mac, each user has their own.
  Matters if you're sharing a box with other developers or
  running multi-tenant agents.
