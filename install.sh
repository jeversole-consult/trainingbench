#!/usr/bin/env bash
# TrainingBench install script — TB-US-107 Phase A
#
# Walks the operator through a TrainingBench install: prereq checks,
# virtualenv creation, Python dependency install, env configuration,
# first-run service start, and end-to-end smoke test.
#
# Usage:
#   ./install.sh              # Level 3 walkthrough (default)
#   ./install.sh --defaults   # Non-interactive; uses sensible defaults
#   ./install.sh --help       # This help
#
# What to expect:
#   - Writes virtualenv to ./venv/
#   - Writes .env, install.manifest.json, logs/*
#   - Prompts for admin email, LLM provider, demo-seed choice
#   - Starts TB briefly to validate first-run + run smoke test
#
# Compatibility:
#   - Linux: developed + tested on Ubuntu 24.04 LTS; other distros
#     untested (attempt at your own risk — see docs/install/linux.md)
#   - macOS (Apple Silicon): Track B only (Ollama-backed inference);
#     CUDA-only deps like bitsandbytes are filtered out
#     (TB-US-130). See docs/install/mac.md for the Mac prep steps.
#   - Windows: not supported directly; use WSL2 and follow the Linux
#     path (see docs/install/windows-wsl2.md).
#
# Written in bash so the installer itself has no venv-or-Python-
# version dependency beyond the system shell.

set -uo pipefail

# ---------------------------------------------------------------------
# Config + colors
# ---------------------------------------------------------------------

TB_INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TB_MANIFEST="$TB_INSTALL_DIR/install.manifest.json"
TB_INSTALL_LOG="$TB_INSTALL_DIR/logs/install.log"
TB_FAILURE_LOG="$TB_INSTALL_DIR/logs/install.failed.log"
TB_VENV="$TB_INSTALL_DIR/venv"
TB_ENV_FILE="$TB_INSTALL_DIR/.env"
TB_ENV_EXAMPLE="$TB_INSTALL_DIR/.env.example"

# Defaults the user can override via walkthrough (Phase A: Linux-only).
# Env vars (if set before invoking install.sh) take precedence over the
# built-in defaults, so --defaults respects pre-exported configuration:
#   APP_PORT=18005 ./install.sh --defaults   # uses port 18005
DEFAULT_PORT="${APP_PORT:-8005}"
DEFAULT_LLM_PROVIDER="${LLM_PROVIDER:-ollama}"
DEFAULT_OLLAMA_MODEL="${OLLAMA_MODEL:-llama3.1:8b}"
DEFAULT_ADMIN_EMAIL="${DEFAULT_ADMIN_EMAIL:-admin@localhost}"

RED=$'\033[0;31m'
YELLOW=$'\033[0;33m'
GREEN=$'\033[0;32m'
BLUE=$'\033[0;34m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

INTERACTIVE=1
TRACK="A"   # populated from GPU detection

# ---------------------------------------------------------------------
# Logging helpers
# ---------------------------------------------------------------------

log_init() {
    mkdir -p "$TB_INSTALL_DIR/logs"
    : > "$TB_INSTALL_LOG"
    # Everything that goes to stdout also goes to install.log
    # We leave stderr untouched so error messages are still highly visible
}

info()    { local m="$*"; echo "${BLUE}${m}${RESET}"; echo "[info]  $m" >> "$TB_INSTALL_LOG"; }
warn()    { local m="$*"; echo "${YELLOW}[warn]  ${m}${RESET}"; echo "[warn]  $m" >> "$TB_INSTALL_LOG"; }
ok()      { local m="$*"; echo "${GREEN}  ✓ ${m}${RESET}"; echo "  ok    $m" >> "$TB_INSTALL_LOG"; }
fail()    { local m="$*"; echo "${RED}  ✗ ${m}${RESET}" >&2; echo "  fail  $m" >> "$TB_INSTALL_LOG"; }
step()    { local m="$*"; echo ""; echo "${BOLD}==> $m${RESET}"; echo "" >> "$TB_INSTALL_LOG"; echo "==> $m" >> "$TB_INSTALL_LOG"; }

# Prompt helpers. In --defaults mode, prompt* functions just return the default.
prompt() {
    # $1 = prompt text, $2 = default value
    local prompt_text="$1"
    local default_value="$2"
    local answer
    if [[ "$INTERACTIVE" != "1" ]]; then
        echo "$default_value"
        return
    fi
    read -r -p "$(echo -e "${BOLD}?${RESET} $prompt_text [${default_value}]: ")" answer
    if [[ -z "$answer" ]]; then
        echo "$default_value"
    else
        echo "$answer"
    fi
}

prompt_yn() {
    # $1 = prompt text, $2 = default (y or n)
    local prompt_text="$1"
    local default_value="$2"
    local answer
    if [[ "$INTERACTIVE" != "1" ]]; then
        echo "$default_value"
        return
    fi
    read -r -p "$(echo -e "${BOLD}?${RESET} $prompt_text [${default_value}]: ")" answer
    if [[ -z "$answer" ]]; then
        echo "$default_value"
    else
        case "$answer" in
            y|Y|yes|YES) echo "y" ;;
            n|N|no|NO)   echo "n" ;;
            *)           echo "$default_value" ;;
        esac
    fi
}

# Write a failure log + abort
die() {
    local step_name="$1"
    local reason="$2"
    local hint="${3:-}"
    fail "$reason"
    {
        echo "install.failed at step: $step_name"
        echo "reason: $reason"
        echo "hint: $hint"
        echo ""
        echo "Prereq snapshot:"
        echo "  Date: $(date -Iseconds)"
        echo "  Pwd: $TB_INSTALL_DIR"
        echo "  OS: $(uname -a)"
        if [[ -f /etc/os-release ]]; then
            echo "  os-release:"
            sed 's/^/    /' /etc/os-release
        fi
        echo "  Python: $(command -v python3 2>/dev/null || echo 'MISSING') ($(python3 --version 2>&1 || echo 'N/A'))"
        echo "  pip: $(command -v pip3 2>/dev/null || echo 'MISSING')"
        echo "  git: $(command -v git 2>/dev/null || echo 'MISSING')"
        echo "  nvidia-smi: $(command -v nvidia-smi 2>/dev/null || echo 'MISSING')"
    } > "$TB_FAILURE_LOG"
    echo ""
    echo "${RED}Install failed.${RESET}"
    echo "Details written to: $TB_FAILURE_LOG"
    echo ""
    if [[ -n "$hint" ]]; then
        echo "${BOLD}Likely fix:${RESET} $hint"
        echo ""
    fi
    exit 1
}

# ---------------------------------------------------------------------
# Arg parsing
# ---------------------------------------------------------------------

while [[ $# -gt 0 ]]; do
    case "$1" in
        --defaults)
            INTERACTIVE=0
            shift
            ;;
        --help|-h)
            sed -n '1,30p' "${BASH_SOURCE[0]}" | sed 's/^# //; s/^#//'
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            echo "Try: ./install.sh --help" >&2
            exit 2
            ;;
    esac
done

# ---------------------------------------------------------------------
# Banner
# ---------------------------------------------------------------------

log_init

cat <<'BANNER'
================================================================
   TrainingBench — Install
================================================================
BANNER

info "Install directory: $TB_INSTALL_DIR"
if [[ "$INTERACTIVE" != "1" ]]; then
    info "Mode: --defaults (non-interactive)"
fi

# ---------------------------------------------------------------------
# Step 1 — Prereq checks
# ---------------------------------------------------------------------

step "Prereq checks"

# OS detection (TB-US-130: Linux primary, macOS secondary, others bail)
TB_OS="$(uname)"
case "$TB_OS" in
    Linux)
        if [[ -f /etc/os-release ]]; then
            . /etc/os-release
            ok "OS detected: ${PRETTY_NAME:-Linux}"
            if [[ "$ID" != "ubuntu" ]]; then
                warn "install.sh was developed on Ubuntu 24.04 LTS. Other distros are untested; proceeding anyway."
            fi
        else
            warn "Could not read /etc/os-release — proceeding but prereqs may need manual review."
        fi
        ;;
    Darwin)
        MAC_VERSION="$(sw_vers -productVersion 2>/dev/null || echo 'unknown')"
        ok "OS detected: macOS $MAC_VERSION"
        warn "macOS is Track B only (Ollama-backed inference). Adapter training (Track A) requires CUDA and will be skipped."
        ;;
    *)
        die "os-check" \
            "Unsupported OS: $TB_OS." \
            "See docs/install/ for supported platforms (Linux, macOS, Windows via WSL2)."
        ;;
esac

# OS-aware install hint for need_bin / warn messages
hint_for() {
    local pkg="$1"
    case "$TB_OS" in
        Darwin) echo "On macOS: brew install $pkg (see docs/install/mac.md)" ;;
        *)      echo "On Ubuntu: sudo apt install $pkg" ;;
    esac
}

# Required system binaries
need_bin() {
    local bin="$1"
    local hint="$2"
    if ! command -v "$bin" >/dev/null 2>&1; then
        die "prereq-check" \
            "Required binary '$bin' not found on PATH." \
            "$hint"
    fi
    ok "$bin present"
}

need_bin python3     "$(hint_for 'python@3.13 (or python3 via your distro package manager)')"
need_bin pip3        "$(hint_for 'python@3.13 (pip ships with brew python)')"
need_bin git         "$(hint_for git)"
need_bin curl        "$(hint_for curl)"

# Python version check
PY_VERSION_MAJOR=$(python3 -c 'import sys; print(sys.version_info.major)')
PY_VERSION_MINOR=$(python3 -c 'import sys; print(sys.version_info.minor)')
if [[ "$PY_VERSION_MAJOR" -lt 3 || "$PY_VERSION_MAJOR" -eq 3 && "$PY_VERSION_MINOR" -lt 11 ]]; then
    die "prereq-check" \
        "Python 3.11+ required (found $PY_VERSION_MAJOR.$PY_VERSION_MINOR)." \
        "On Ubuntu 24.04 LTS, python3 is 3.12+ by default. Check your Python install."
fi
ok "Python $PY_VERSION_MAJOR.$PY_VERSION_MINOR"

# Verify venv module
if ! python3 -c 'import venv' 2>/dev/null; then
    die "prereq-check" \
        "Python 'venv' module not available." \
        "$(hint_for 'python3-venv (bundled with brew python on macOS)')"
fi
ok "python3 -m venv available"

# Track-A-only prereqs: OCR binaries
has_tesseract=0
has_poppler=0
command -v tesseract >/dev/null 2>&1 && has_tesseract=1 && ok "tesseract present (OCR for scanned PDFs)"
command -v pdftoppm  >/dev/null 2>&1 && has_poppler=1  && ok "poppler-utils present (PDF rasterization for OCR)"
if [[ "$has_tesseract" -eq 0 || "$has_poppler" -eq 0 ]]; then
    warn "OCR fallback for scanned PDFs will not work:"
    [[ "$has_tesseract" -eq 0 ]] && warn "  $(hint_for tesseract)"
    [[ "$has_poppler"  -eq 0 ]] && warn "  $(hint_for poppler)"
    warn "  non-scanned PDF upload still works."
fi

# GPU detection → tier (TB-US-130: force Track B on Darwin regardless)
if [[ "$TB_OS" == "Darwin" ]]; then
    TRACK="B"
    ok "Tier: B (macOS: Ollama-backed inference; adapter training not supported)"
elif command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi >/dev/null 2>&1; then
    TRACK="A"
    GPU_INFO=$(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader | head -1)
    ok "NVIDIA GPU detected: $GPU_INFO"
    ok "Tier: A (training-capable, LLM_PROVIDER=peft available)"
else
    TRACK="B"
    warn "No NVIDIA GPU detected."
    ok "Tier: B (CPU-only, LLM_PROVIDER=ollama or openai)"
fi

# Memory check (warn only)
MEM_GB=""
if [[ -f /proc/meminfo ]]; then
    MEM_KB=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
    MEM_GB=$((MEM_KB / 1024 / 1024))
elif [[ "$TB_OS" == "Darwin" ]]; then
    MEM_BYTES=$(sysctl -n hw.memsize 2>/dev/null || echo "")
    if [[ -n "$MEM_BYTES" ]]; then
        MEM_GB=$((MEM_BYTES / 1024 / 1024 / 1024))
    fi
fi
if [[ -n "$MEM_GB" ]]; then
    if [[ "$MEM_GB" -lt 32 ]]; then
        warn "System RAM: ${MEM_GB} GB (32+ GB recommended for Track A; ok for Track B)"
    else
        ok "System RAM: ${MEM_GB} GB"
    fi
fi

# Disk space
DISK_AVAIL_KB=$(df -k "$TB_INSTALL_DIR" | awk 'NR==2 { print $4 }')
DISK_AVAIL_GB=$((DISK_AVAIL_KB / 1024 / 1024))
if [[ "$DISK_AVAIL_GB" -lt 30 ]]; then
    warn "Only ${DISK_AVAIL_GB} GB free at install directory (30+ GB recommended). Proceeding."
else
    ok "Disk space: ${DISK_AVAIL_GB} GB free"
fi

# ---------------------------------------------------------------------
# Step 2 — Walkthrough prompts (Level 3)
# ---------------------------------------------------------------------

step "Configuration"

# R12: tier override
if [[ "$INTERACTIVE" == "1" ]]; then
    track_default="$TRACK"
    answer=$(prompt_yn "Use Tier $TRACK as detected?" "y")
    if [[ "$answer" == "n" ]]; then
        if [[ "$TRACK" == "A" ]]; then TRACK="B"; else TRACK="A"; fi
        info "Tier overridden to: $TRACK"
    fi
fi

# R14: LLM provider (depends on tier)
if [[ "$TRACK" == "A" ]]; then
    LLM_PROVIDER=$(prompt "LLM provider [peft/ollama/openai]" "peft")
else
    LLM_PROVIDER=$(prompt "LLM provider [ollama/openai]" "$DEFAULT_LLM_PROVIDER")
fi

# Provider-specific extra config
case "$LLM_PROVIDER" in
    ollama)
        OLLAMA_MODEL=$(prompt "Ollama model tag" "$DEFAULT_OLLAMA_MODEL")
        OLLAMA_BASE_URL=$(prompt "Ollama base URL" "http://localhost:11434")
        if ! curl -s -o /dev/null --max-time 2 "$OLLAMA_BASE_URL"/api/tags; then
            warn "Ollama not reachable at $OLLAMA_BASE_URL (ok if you plan to start it later)."
        fi
        ;;
    openai)
        OPENAI_KEY=$(prompt "OpenAI API key (required for openai provider)" "")
        if [[ -z "$OPENAI_KEY" ]]; then
            warn "Empty OpenAI key — chat will fail at runtime until you set OPENAI_API_KEY in .env"
        fi
        OPENAI_MODEL=$(prompt "OpenAI model" "gpt-3.5-turbo")
        ;;
    peft)
        ok "LLM_PROVIDER=peft: adapter path will be configured post-install when you train one."
        ;;
esac

# R15: admin email
ADMIN_EMAIL=$(prompt "Admin email (for first-run admin account)" "$DEFAULT_ADMIN_EMAIL")

# R11: port
APP_PORT=$(prompt "TrainingBench HTTP port" "$DEFAULT_PORT")

# R16: demo seed
WANT_DEMO=$(prompt_yn "Seed the math-example demo (downloads GSM8K)?" "y")

# Confirmation summary
info ""
info "Summary:"
info "  Tier:          $TRACK"
info "  LLM provider:  $LLM_PROVIDER"
info "  Port:          $APP_PORT"
info "  Admin email:   $ADMIN_EMAIL"
info "  Demo seed:     $WANT_DEMO"
info ""
confirm=$(prompt_yn "Proceed with install?" "y")
if [[ "$confirm" != "y" ]]; then
    die "walkthrough" "Install aborted by operator." "Re-run when ready."
fi

# ---------------------------------------------------------------------
# Step 3 — Virtualenv
# ---------------------------------------------------------------------

step "Virtualenv"

if [[ -d "$TB_VENV" ]]; then
    info "Existing venv detected at $TB_VENV"
    if [[ "$INTERACTIVE" == "1" ]]; then
        resume=$(prompt_yn "Reuse existing venv (fastest) instead of recreating?" "y")
        if [[ "$resume" == "n" ]]; then
            info "Removing existing venv..."
            rm -rf "$TB_VENV"
        fi
    else
        info "Reusing existing venv (--defaults mode)"
    fi
fi

if [[ ! -d "$TB_VENV" ]]; then
    info "Creating virtualenv at $TB_VENV..."
    if ! python3 -m venv "$TB_VENV"; then
        die "venv-create" "python3 -m venv failed." "On Ubuntu: sudo apt install python3-venv"
    fi
fi
ok "venv ready"

# Upgrade pip
"$TB_VENV/bin/pip" install --quiet --upgrade pip >> "$TB_INSTALL_LOG" 2>&1 || warn "pip upgrade failed (non-fatal)"
ok "pip upgraded"

# ---------------------------------------------------------------------
# Step 4 — Python deps
# ---------------------------------------------------------------------

step "Python dependencies"

# Track A on CUDA 12.x needs a specific torch wheel index. We detect this
# by looking for nvidia-smi output; if driver reports CUDA 12.x the user
# gets the cu128 wheel first.
if [[ "$TRACK" == "A" ]]; then
    CUDA_VERSION=$(nvidia-smi 2>/dev/null | grep -oE "CUDA Version: [0-9.]+" | awk '{print $3}' | head -1)
    if [[ -n "$CUDA_VERSION" ]]; then
        CUDA_MAJOR=$(echo "$CUDA_VERSION" | cut -d. -f1)
        info "NVIDIA driver reports CUDA $CUDA_VERSION"
        if [[ "$CUDA_MAJOR" == "12" ]]; then
            info "Installing torch from PyTorch CUDA 12.8 wheel index (matches driver)..."
            "$TB_VENV/bin/pip" install --quiet torch --index-url https://download.pytorch.org/whl/cu128 >> "$TB_INSTALL_LOG" 2>&1 \
                || die "pip-torch" "torch install from cu128 index failed." "See $TB_INSTALL_LOG"
            ok "torch (cu128) installed"
        else
            info "Using default torch wheel for CUDA $CUDA_MAJOR.x"
        fi
    fi
fi

# TB-US-130: on macOS, filter CUDA-only deps (bitsandbytes) that have no
# Apple Silicon wheel. requirements.txt stays OS-neutral; filtering here
# keeps platform logic in install.sh.
REQ_FILE="$TB_INSTALL_DIR/requirements.txt"
if [[ "$TB_OS" == "Darwin" ]]; then
    REQ_FILE_MAC="$TB_INSTALL_DIR/.requirements-mac.txt"
    info "macOS: filtering CUDA-only deps from requirements.txt..."
    grep -v -E "^(bitsandbytes)" "$TB_INSTALL_DIR/requirements.txt" > "$REQ_FILE_MAC"
    REQ_FILE="$REQ_FILE_MAC"
fi

info "Installing Python dependencies (this takes several minutes)..."
if ! "$TB_VENV/bin/pip" install -r "$REQ_FILE" >> "$TB_INSTALL_LOG" 2>&1; then
    die "pip-install" "requirements install failed." "Check $TB_INSTALL_LOG for the pip output."
fi
ok "Python dependencies installed"

# ---------------------------------------------------------------------
# Step 5 — Env file
# ---------------------------------------------------------------------

step "Environment file"

if [[ -f "$TB_ENV_FILE" ]]; then
    warn "Existing .env detected. Not overwriting; your current values are preserved."
else
    if [[ ! -f "$TB_ENV_EXAMPLE" ]]; then
        die "env-write" ".env.example missing from repo." "Reinstall TrainingBench; this file ships with the distribution."
    fi
    cp "$TB_ENV_EXAMPLE" "$TB_ENV_FILE"
    # Append uncommented overrides for the walkthrough's answers
    cat >> "$TB_ENV_FILE" <<ENVEOF

# ---------------------------------------------------------------------
# Values set by install.sh at $(date -Iseconds)
# ---------------------------------------------------------------------
APP_PORT=$APP_PORT
LLM_PROVIDER=$LLM_PROVIDER
DEFAULT_ADMIN_EMAIL=$ADMIN_EMAIL
ENVEOF
    case "$LLM_PROVIDER" in
        ollama)
            cat >> "$TB_ENV_FILE" <<ENVEOF
OLLAMA_MODEL=$OLLAMA_MODEL
OLLAMA_BASE_URL=$OLLAMA_BASE_URL
ENVEOF
            ;;
        openai)
            cat >> "$TB_ENV_FILE" <<ENVEOF
OPENAI_API_KEY=$OPENAI_KEY
OPENAI_MODEL=$OPENAI_MODEL
ENVEOF
            ;;
    esac
    ok ".env created"
fi

# ---------------------------------------------------------------------
# Step 6 — Demo seed (optional)
# ---------------------------------------------------------------------

if [[ "$WANT_DEMO" == "y" ]]; then
    step "Demo seed — GSM8K training + eval data"
    info "This downloads ~5 MB from HuggingFace and reformats it for TB's harness."
    if ! "$TB_VENV/bin/python" "$TB_INSTALL_DIR/scripts/download_gsm8k.py" >> "$TB_INSTALL_LOG" 2>&1; then
        warn "download_gsm8k.py failed; skipping demo seed. Chat path still works. See $TB_INSTALL_LOG."
    else
        if ! "$TB_VENV/bin/python" "$TB_INSTALL_DIR/scripts/prep_math_example_jsonl.py" >> "$TB_INSTALL_LOG" 2>&1; then
            warn "prep_math_example_jsonl.py failed; demo seed partial. See $TB_INSTALL_LOG."
        else
            ok "Demo training/eval data seeded"
        fi
    fi
else
    info "Skipping demo seed (operator choice)."
fi

# ---------------------------------------------------------------------
# Step 7 — First-run start + credential capture
# ---------------------------------------------------------------------

step "First-run startup"

# Start the service in the background, capture stdout for credential banner.
TB_PIDFILE="$TB_INSTALL_DIR/logs/install-firstrun.pid"
TB_FIRSTRUN_STDOUT="$TB_INSTALL_DIR/logs/install-firstrun.stdout"

info "Starting TrainingBench to run first-run initialization..."
(
    cd "$TB_INSTALL_DIR"
    nohup "$TB_VENV/bin/python" -m uvicorn backend.api.main:app \
        --host 127.0.0.1 --port "$APP_PORT" \
        > "$TB_FIRSTRUN_STDOUT" 2>&1 &
    echo $! > "$TB_PIDFILE"
)
FIRSTRUN_PID=$(cat "$TB_PIDFILE")

cleanup_firstrun() {
    if [[ -n "${FIRSTRUN_PID:-}" ]] && kill -0 "$FIRSTRUN_PID" 2>/dev/null; then
        kill "$FIRSTRUN_PID" 2>/dev/null || true
        sleep 1
        kill -9 "$FIRSTRUN_PID" 2>/dev/null || true
    fi
    rm -f "$TB_PIDFILE"
}
trap cleanup_firstrun EXIT

# Wait for the service to respond on /version. First-boot can take
# significantly longer than steady-state because the HuggingFace
# embedding model (~85 MB) is downloaded on first start. 180 seconds
# covers typical home bandwidth; on constrained connections, operators
# can override via TB_FIRSTRUN_TIMEOUT_S.
FIRSTRUN_TIMEOUT_S="${TB_FIRSTRUN_TIMEOUT_S:-180}"
info "Waiting for service to come up (timeout: ${FIRSTRUN_TIMEOUT_S}s; first boot downloads an embedding model)..."
service_up=0
for i in $(seq 1 "$FIRSTRUN_TIMEOUT_S"); do
    if curl -s -f --max-time 2 "http://127.0.0.1:$APP_PORT/version" >/dev/null 2>&1; then
        service_up=1
        break
    fi
    sleep 1
done

if [[ "$service_up" != "1" ]]; then
    cleanup_firstrun
    die "first-run" "Service did not come up in ${FIRSTRUN_TIMEOUT_S}s." \
        "Check logs/install-firstrun.stdout and logs/install.log for startup errors. If you're on slow bandwidth and the embedding model is still downloading, re-run with TB_FIRSTRUN_TIMEOUT_S=600 ./install.sh"
fi
ok "Service responding on port $APP_PORT"

# TB-US-116: admin seeds with "changeme" + forced change on first login,
# matching tbench. Prefer the banner readback (handles env-override
# cases where the operator set DEFAULT_ADMIN_PASSWORD in .env) and fall
# back to the known default.
ADMIN_PASSWORD=$(grep -A1 "FIRST-RUN ADMIN" "$TB_FIRSTRUN_STDOUT" | grep -oE "password: .+" | head -1 | cut -d' ' -f2- || echo "")
if [[ -z "$ADMIN_PASSWORD" ]]; then
    ADMIN_PASSWORD="changeme"
fi
ok "First-run admin password captured"

# ---------------------------------------------------------------------
# Step 8 — Smoke test
# ---------------------------------------------------------------------

step "Smoke test"

smoke_passed=0
smoke_failed=0
smoke_status() {
    if [[ "$1" == "pass" ]]; then
        ok "$2"
        smoke_passed=$((smoke_passed + 1))
    else
        fail "$2"
        smoke_failed=$((smoke_failed + 1))
    fi
}

# Delegate to smoke-test.sh with the credentials we captured
if [[ -x "$TB_INSTALL_DIR/scripts/smoke-test.sh" ]]; then
    info "Running scripts/smoke-test.sh..."
    if "$TB_INSTALL_DIR/scripts/smoke-test.sh" \
        --port "$APP_PORT" \
        --admin-password "$ADMIN_PASSWORD" \
        --chat-password "changeme" \
        >> "$TB_INSTALL_LOG" 2>&1; then
        smoke_status pass "Smoke test passed"
    else
        smoke_status fail "Smoke test failed (see logs/install.log)"
    fi
else
    warn "scripts/smoke-test.sh not found or not executable; skipping."
fi

# ---------------------------------------------------------------------
# Step 9 — Stop first-run service + write manifest
# ---------------------------------------------------------------------

step "Finalizing"

cleanup_firstrun

TB_COMMIT=$(cd "$TB_INSTALL_DIR" && git rev-parse HEAD 2>/dev/null || echo "unknown")
cat > "$TB_MANIFEST" <<MANIFEST
{
    "installed_at": "$(date -Iseconds)",
    "tb_commit_sha": "$TB_COMMIT",
    "tier": "$TRACK",
    "llm_provider": "$LLM_PROVIDER",
    "app_port": $APP_PORT,
    "python_version": "$PY_VERSION_MAJOR.$PY_VERSION_MINOR",
    "os_pretty_name": "${PRETTY_NAME:-unknown}",
    "install_mode": "$([ $INTERACTIVE -eq 1 ] && echo walkthrough || echo defaults)",
    "demo_seed": "$WANT_DEMO",
    "smoke_passed": $smoke_passed,
    "smoke_failed": $smoke_failed
}
MANIFEST
ok "Manifest written: $TB_MANIFEST"

# ---------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------

echo ""
echo "================================================================"
if [[ "$smoke_failed" -eq 0 ]]; then
    echo "${GREEN}${BOLD}Install complete.${RESET}"
else
    echo "${YELLOW}${BOLD}Install complete, but smoke test had failures.${RESET}"
fi
echo "================================================================"
echo ""
echo "Credentials:"
echo "  Admin login: username ${BOLD}admin${RESET} / password ${BOLD}changeme${RESET} (change on first login)"
echo "  Chat login:  username ${BOLD}tbench${RESET} / password ${BOLD}changeme${RESET} (change on first login)"
echo ""
echo "To start TrainingBench:"
# TB-US-130: GNU realpath --relative-to isn't on macOS BSD realpath.
# Use python3 os.path.relpath for a portable relative path.
VENV_RELPATH=$(python3 -c "import os,sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))" "$TB_VENV" "$PWD")
echo "  $VENV_RELPATH/bin/python -m uvicorn backend.api.main:app --host 127.0.0.1 --port $APP_PORT"
echo ""
echo "Then open your browser to: ${BOLD}http://localhost:$APP_PORT${RESET}"
echo ""
if [[ "$smoke_failed" -ne 0 ]]; then
    echo "Smoke test failures: see $TB_INSTALL_LOG"
    echo "To re-run smoke test after fixing: ./scripts/smoke-test.sh"
    echo ""
fi
echo "Logs: $TB_INSTALL_LOG"
echo ""

exit 0
