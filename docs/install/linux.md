# Installing TrainingBench on Linux (non-Ubuntu distros)

This is a **prep guide for Linux users whose distro isn't Ubuntu
24.04.** It replaces [INSTALL.md](../../INSTALL.md)'s Step 1
(`apt install ...`) with distro-equivalent commands, then hands
you back to INSTALL.md at Step 2 (Install Ollama). The rest of
the install — Ollama, clone, venv, config, backend start — is
distro-neutral once the system prereqs are in place.

**If you're on Ubuntu 24.04**, skip this doc entirely and follow
[INSTALL.md](../../INSTALL.md) from Step 1.

---

## Which distro does this cover?

Direct coverage for the four major non-Ubuntu Linux families:

| Family | Representative distros |
|---|---|
| Fedora / RHEL (`dnf`) | Fedora, RHEL, Rocky Linux, AlmaLinux, CentOS Stream |
| Arch (`pacman`) | Arch Linux, Manjaro, EndeavourOS |
| openSUSE (`zypper`) | openSUSE Tumbleweed, openSUSE Leap |
| Debian (non-Ubuntu, `apt`) | Debian stable/testing/sid, Linux Mint Debian Edition |

Ubuntu derivatives (Linux Mint on Ubuntu, Pop!_OS, Elementary,
Kubuntu, Xubuntu) follow the Ubuntu path — use INSTALL.md
directly.

If your distro isn't listed, the commands below should
generalize: your package manager's names will differ, but the
roles are the same six system dependencies TB needs.

---

## Step 1 (distro-specific): install system prereqs

Pick your family. Each command installs the same six roles:
Python 3 + pip + venv, git, OCR fallback (`tesseract`), PDF
tools (`poppler`), a build toolchain, and `zstd` (required by
Ollama's installer).

### Fedora / RHEL (dnf)

```bash
sudo dnf install -y \
    python3 python3-pip \
    git \
    tesseract \
    poppler-utils \
    gcc make \
    zstd
```

- Python 3 ships with `venv` built-in on Fedora/RHEL — no
  separate `python3-venv` package needed.
- For the full build toolchain (equivalent to Ubuntu's
  `build-essential`), you can also install the
  `@development-tools` group: `sudo dnf groupinstall -y
  "Development Tools"`. Needed if `pip install bitsandbytes`
  fails on wheel compilation.

### Arch (pacman)

```bash
sudo pacman -S --needed \
    python python-pip \
    git \
    tesseract \
    poppler \
    base-devel \
    zstd
```

- On Arch, `python` means Python 3 (there is no Python 2
  package). `pip` and `venv` are part of the main `python`
  package.
- `base-devel` is the group containing gcc, make, and related
  tools — Arch's equivalent of `build-essential`.

### openSUSE (zypper)

```bash
sudo zypper install -y \
    python3 python3-pip python3-virtualenv \
    git \
    tesseract-ocr \
    poppler-tools \
    patterns-devel-base-devel_basis \
    zstd
```

- openSUSE uses `python3-virtualenv` for the venv module;
  slightly different naming from Ubuntu.
- `patterns-devel-base-devel_basis` is openSUSE's pattern
  for a minimal build toolchain.

### Debian (non-Ubuntu, apt)

Identical to INSTALL.md's Step 1 — Debian and Ubuntu share
the same package names:

```bash
sudo apt update
sudo apt install -y \
    python3 python3-venv python3-pip \
    git \
    tesseract-ocr \
    poppler-utils \
    build-essential \
    zstd
```

If you're on Debian stable (bookworm) the Python version in
the repos may be older than 3.11. TB works with 3.11, 3.12,
or 3.13 — if `python3 --version` shows 3.10 or earlier, you
may need to pull a newer Python from backports or use
`pyenv`.

---

## NVIDIA driver (Track A only)

If you plan to train adapters (Track A, GPU-equipped install),
you need the NVIDIA proprietary driver. The distro-specific
paths:

| Distro | Primary install path |
|---|---|
| Fedora | [RPM Fusion nonfree repo](https://rpmfusion.org/Howto/NVIDIA) + `sudo dnf install akmod-nvidia` |
| RHEL / Rocky / Alma | ELRepo (`sudo dnf install kmod-nvidia`) or NVIDIA's official RHEL repo |
| Arch | `sudo pacman -S nvidia` (kernel-matched) or AUR for specific driver versions |
| openSUSE | [NVIDIA community repo](https://en.opensuse.org/SDB:NVIDIA_drivers) |
| Debian | [Debian wiki NVIDIA guide](https://wiki.debian.org/NvidiaGraphicsDrivers) — use contrib/non-free repo components |

Verify after install (and a reboot) with `nvidia-smi`. You
should see your GPU listed with a recent driver version. If
`nvidia-smi` errors, fix the driver before proceeding — the
rest of the install assumes a working CUDA environment.

**Track B (CPU-only, Ollama inference) users: skip this step.**

---

## Step 2 onward: follow INSTALL.md

With system prereqs installed, you're at the same starting
point as a fresh Ubuntu install. Continue with
[INSTALL.md](../../INSTALL.md) at:

- **Step 2**: Install Ollama + pull the base model (the
  `curl -fsSL https://ollama.com/install.sh | sh` installer
  works on all major Linux distros; the `zstd` dependency is
  covered by the Step 1 commands above).
- **Step 3**: Clone TrainingBench.
- **Step 4**: Create a virtualenv and install Python
  dependencies. If you're on Track A, read Step 4a carefully
  — the CUDA 12.x vs 13.x torch wheel choice applies to all
  Linux distros.
- **Step 5**: Configure the environment.
- **Step 6**: Start the backend.
- **Step 7**: Verify the install end-to-end.

---

## Distro-specific notes while following INSTALL.md

- **Python version**. INSTALL.md assumes Python 3.11, 3.12,
  or 3.13. Check with `python3 --version` after Step 1. On
  older distros (Debian stable, RHEL 8), the system Python
  may be too old; use `pyenv`, `conda`, or a distro backport
  to get a newer interpreter before Step 4.
- **Service management**. `./install.sh` and uvicorn run as
  your user — no systemd units are created by TB itself.
  Ollama's installer may or may not register a systemd unit
  depending on your distro's init system. Check with
  `systemctl status ollama` after Step 2.
- **Filesystem paths**. All TB paths are relative to your
  project directory. No distro-specific path conventions
  come into play.

---

## When something goes wrong

Everything in INSTALL.md's own troubleshooting table
applies here. Distro-specific extras:

| Symptom | Likely cause | Fix |
|---|---|---|
| `pip install` fails compiling `bitsandbytes` | Build toolchain not fully installed | Install the full dev-tools group for your distro (Fedora: `@development-tools`; Arch: ensure `base-devel` was selected; openSUSE: the `patterns-devel-*` metapackage) |
| `tesseract` command works but TB complains OCR is unavailable | Package named differently; wrong binary on PATH | `which tesseract` should show the path; if missing, confirm the correct package name for your distro |
| `nvidia-smi` not found after reboot | Driver install incomplete or kernel mismatch | Reinstall per your distro's NVIDIA guide; some distros (Arch, Fedora) require matching the kernel and driver versions |
| Ollama's installer fails mid-extraction | `zstd` not installed | Install zstd (`sudo <pkg-mgr> install zstd`); re-run the Ollama installer |

For anything else, INSTALL.md's own troubleshooting table
covers the generic Linux cases.
