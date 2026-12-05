#!/usr/bin/env bash
# TrainingBench smoke test — TB-US-107 Phase A
#
# Runs four end-to-end checks against a running TB install:
#   1. /version endpoint responds (service health)
#   2. admin login round-trip (auth DB + session signing)
#   3. tbench login round-trip (second account exists + works)
#   4. chat round-trip as tbench (RAG + LLM provider actually works)
#
# Usage (standalone, after TB is running):
#   ./scripts/smoke-test.sh
#   ./scripts/smoke-test.sh --port 8005
#   ./scripts/smoke-test.sh --admin-password '<pw>' --chat-password changeme
#   ./scripts/smoke-test.sh --skip-chat   # skip the LLM round-trip
#
# Credential sources (in priority order):
#   1. --admin-password / --chat-password flags
#   2. logs/first-run-admin.txt (admin only)
#   3. defaults: admin=unknown, chat=changeme
#
# Exit code:
#   0 if all checks pass; 1 if any failed.

set -uo pipefail

TB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PORT="${APP_PORT:-8005}"
ADMIN_PW=""
CHAT_PW="changeme"
SKIP_CHAT=0

RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

while [[ $# -gt 0 ]]; do
    case "$1" in
        --port)            PORT="$2"; shift 2 ;;
        --admin-password)  ADMIN_PW="$2"; shift 2 ;;
        --chat-password)   CHAT_PW="$2"; shift 2 ;;
        --skip-chat)       SKIP_CHAT=1; shift ;;
        --help|-h)
            sed -n '1,20p' "${BASH_SOURCE[0]}" | sed 's/^# //; s/^#//'
            exit 0
            ;;
        *)
            echo "Unknown arg: $1" >&2
            exit 2
            ;;
    esac
done

# Fall back to logs/first-run-admin.txt for admin password if not given
if [[ -z "$ADMIN_PW" && -f "$TB_DIR/logs/first-run-admin.txt" ]]; then
    ADMIN_PW=$(grep -oE "^password: .+" "$TB_DIR/logs/first-run-admin.txt" | head -1 | cut -d' ' -f2- || echo "")
fi

BASE_URL="http://127.0.0.1:$PORT"

pass=0
fail=0

check() {
    # $1 = label, $2 = cmd (as a single string)
    local label="$1"
    local cmd="$2"
    if eval "$cmd" >/dev/null 2>&1; then
        echo "${GREEN}  ✓ $label${RESET}"
        pass=$((pass + 1))
    else
        echo "${RED}  ✗ $label${RESET}"
        fail=$((fail + 1))
    fi
}

echo ""
echo "${BOLD}TrainingBench smoke test${RESET}"
echo "  URL: $BASE_URL"
echo ""

# 1. Service responds
check "/version responds" \
    "curl -s -f --max-time 5 '$BASE_URL/version'"

# If service isn't up, further tests don't make sense
if [[ "$fail" -gt 0 ]]; then
    echo ""
    echo "${RED}${BOLD}Service not reachable — stopping further checks.${RESET}"
    echo "Is TrainingBench running on port $PORT?"
    echo "Start it with:"
    echo "  cd $TB_DIR && venv/bin/python -m uvicorn backend.api.main:app --host 127.0.0.1 --port $PORT"
    exit 1
fi

# Helper: POST login, capture session token
do_login() {
    # $1 = username, $2 = password → prints token to stdout, nonzero exit on fail
    local u="$1" p="$2"
    local resp
    resp=$(curl -s --max-time 10 -X POST "$BASE_URL/auth/login" \
        -H "Content-Type: application/json" \
        -d "{\"username\":\"$u\",\"password\":\"$p\"}")
    if [[ -z "$resp" ]]; then return 1; fi
    # Parse "session_token":"..." out of the JSON
    local token
    token=$(echo "$resp" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
    if d.get("success") and d.get("session_token"):
        print(d["session_token"])
    else:
        sys.exit(1)
except Exception:
    sys.exit(1)
')
    if [[ -z "$token" ]]; then return 1; fi
    echo "$token"
}

# 2. admin login
if [[ -z "$ADMIN_PW" ]]; then
    echo "${YELLOW}  - admin login: skipping (no password available — pass --admin-password)${RESET}"
else
    if TOKEN=$(do_login "admin" "$ADMIN_PW"); then
        echo "${GREEN}  ✓ admin login round-trip${RESET}"
        pass=$((pass + 1))
    else
        echo "${RED}  ✗ admin login round-trip${RESET}"
        fail=$((fail + 1))
    fi
fi

# 3. tbench login
if TBENCH_TOKEN=$(do_login "tbench" "$CHAT_PW"); then
    echo "${GREEN}  ✓ tbench login round-trip${RESET}"
    pass=$((pass + 1))
else
    echo "${RED}  ✗ tbench login round-trip (password may have been changed; try --chat-password)${RESET}"
    fail=$((fail + 1))
    TBENCH_TOKEN=""
fi

# 4. chat round-trip
if [[ "$SKIP_CHAT" -eq 1 ]]; then
    echo "${YELLOW}  - chat round-trip: skipped (--skip-chat)${RESET}"
elif [[ -z "$TBENCH_TOKEN" ]]; then
    echo "${YELLOW}  - chat round-trip: skipped (no tbench session)${RESET}"
else
    resp=$(curl -s --max-time 60 -X POST "$BASE_URL/query" \
        -H "Content-Type: application/json" \
        -H "Authorization: Bearer $TBENCH_TOKEN" \
        -d '{"question":"What is 2+2?"}' 2>/dev/null)
    if [[ -n "$resp" ]] && echo "$resp" | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
    # Accept any non-empty "answer" field as success
    ans = d.get("answer", "")
    if not isinstance(ans, str) or len(ans.strip()) == 0:
        sys.exit(1)
except Exception:
    sys.exit(1)
' >/dev/null 2>&1; then
        echo "${GREEN}  ✓ chat round-trip (got non-empty response)${RESET}"
        pass=$((pass + 1))
    else
        echo "${RED}  ✗ chat round-trip (no valid response — check LLM_PROVIDER config)${RESET}"
        fail=$((fail + 1))
    fi
fi

# ---------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------

echo ""
echo "${BOLD}Smoke test: $pass passed, $fail failed${RESET}"
echo ""

if [[ "$fail" -eq 0 ]]; then
    exit 0
else
    exit 1
fi
