# Installing TrainingBench on Windows (via WSL2)

This is a **prep guide for Windows users**. It walks through getting
a WSL2 Ubuntu environment ready to run TrainingBench. Once you have
the WSL2 shell sitting in a project directory, the
[Ubuntu walkthrough](linux-ubuntu.md) takes over — WSL2 Ubuntu is
just Ubuntu from TrainingBench's perspective.

---

## Prerequisites

- Windows 10 (version 2004 or newer) or Windows 11
- Administrator access to Windows (needed once to enable WSL2)
- A broadband connection — you'll download Ubuntu (~400 MB), the
  Ollama base model (~5 GB), and Python packages (several GB)

---

## Step 1: Install WSL2 and Ubuntu

Open **PowerShell as Administrator** and run:

```powershell
wsl --install -d Ubuntu-24.04
```

Reboot Windows when prompted. After reboot, launch "Ubuntu 24.04"
from the Start menu. On first run it will:

1. Finish unpacking the Ubuntu distro
2. Ask you to create a Linux username and password

The username you pick becomes your Linux user. Example: typing
`yourname` creates `/home/yourname` as your home directory. The
password you set is for `sudo` inside WSL2 only — it is not synced
to your Windows account.

**Verify you landed on WSL2 (not WSL1)**. Back in PowerShell:

```powershell
wsl --list --verbose
```

Your Ubuntu distro should show `VERSION 2`. If it shows `VERSION 1`,
convert it:

```powershell
wsl --set-version Ubuntu-24.04 2
```

---

## Step 2: Create a project directory

Launch Ubuntu — you'll land at `/home/<your-username>`. Create a
directory for this install:

```bash
mkdir ~/trainingbench
cd ~/trainingbench
```

You can name it whatever you like. The rest of this guide assumes
you run the commands from inside your project directory.

**Keep the install on the WSL2 filesystem.** `/home/<username>/...`
is fast. `/mnt/c/...` (your Windows drive mounted into WSL2) is
dramatically slower for the thousands of small files `pip install`
writes — a 10-minute install there can take an hour.

---

## Step 3 (optional): Verify WSL2 ↔ Windows networking

TrainingBench runs inside WSL2; you'll use it from a Windows
browser. On modern WSL2 releases this works out of the box, but
confirming it takes 30 seconds and catches the broken-networking
case before you download a 5 GB model.

From your WSL2 shell:

```bash
cd /tmp
python3 -m http.server 8000
```

Leave that running. Open your Windows browser to
`http://localhost:8000`. You should see the `/tmp` directory
listing. `Ctrl-C` the server when done, then:

```bash
cd ~/trainingbench
```

If the browser can't reach it, troubleshoot WSL2 networking before
continuing. Microsoft's docs cover the common fixes.

---

## Step 4: Continue with the Ubuntu walkthrough

Everything from here is identical to a native Linux install. Open
[linux-ubuntu.md](linux-ubuntu.md) and follow Steps 1 through 7:

- **Step 1**: Install system binaries (`sudo apt install …`)
- **Step 2**: Install Ollama + pull the base model
- **Step 3**: Clone TrainingBench
- **Step 4**: Create a virtualenv and install Python dependencies
- **Step 5**: Configure the environment
- **Step 6**: Start the backend
- **Step 7**: Verify the install end-to-end

---

## WSL2-specific notes while following the Ubuntu walkthrough

- **`--host 127.0.0.1` is the recommended bind.** Modern WSL2
  (Windows 11 with mirrored-mode networking) shares localhost
  between WSL2 and Windows, so a backend bound to `127.0.0.1`
  inside WSL2 is reachable from your Windows browser at
  `http://localhost:8005` without exposing the service beyond
  the loopback. `install.sh`'s completion message points you at
  this form.

- **`--host 0.0.0.0` fallback.** On older WSL2 or installs
  without mirrored networking, `127.0.0.1` may not be reachable
  from the Windows side. If `http://localhost:8005` can't
  connect, restart with `--host 0.0.0.0` instead. This binds to
  all interfaces, including the WSL2-to-Windows bridge, at the
  cost of exposing the service beyond localhost.

- **GPU passthrough (Track A users only).** If your Windows host
  has an NVIDIA GPU and you want Track A (adapter training) inside
  WSL2, install Microsoft's CUDA-on-WSL driver on the Windows side
  per NVIDIA's docs. `nvidia-smi` inside WSL2 should list the GPU.
  If you only plan to run inference (Track B, Ollama-backed), no
  GPU passthrough is needed.

- **Two terminals is normal.** Step 6 of the walkthrough starts a
  long-running uvicorn process. Open a second WSL2 shell for any
  other commands. Don't `Ctrl-C` the server unless you want to
  stop it.

---

## When something goes wrong

Most WSL2-specific issues fall into three buckets:

| Symptom | Likely cause | Fix |
|---|---|---|
| Windows browser can't reach `localhost:8005` | Older WSL2 without mirrored networking; `127.0.0.1` bind not reachable from Windows | Restart uvicorn with `--host 0.0.0.0` |
| `pip install` is painfully slow | Install directory is on `/mnt/c/...` | Move install into WSL2 filesystem (`~/trainingbench`) |
| `wsl` command not recognized on Windows | WSL feature not enabled | Rerun `wsl --install` from an admin PowerShell |
| Ubuntu shell closes immediately on first launch | Distro install incomplete | `wsl --unregister Ubuntu-24.04` then `wsl --install -d Ubuntu-24.04` |

Everything else is Linux-generic — see the Ubuntu walkthrough's
own troubleshooting table.
