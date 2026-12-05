#!/usr/bin/env bash
# publish-redacted.sh — TB-US-108
#
# Produce a redacted-history branch ready for publication to a fresh
# public remote. Verifies the working tree is clean (no .scrub-targets
# patterns appear in tracked files), then creates an orphan branch
# with a single initial commit containing the current working tree.
#
# Does NOT push. Operator pushes manually after reviewing the orphan
# branch.
#
# Usage:
#   ./scripts/publish-redacted.sh --dry-run
#   ./scripts/publish-redacted.sh --target-branch <name> --commit-message "msg"
#   ./scripts/publish-redacted.sh --help
#
# Flags:
#   --dry-run              Run verification only; do not create branch.
#                          Default behavior if --target-branch is omitted.
#   --target-branch NAME   Orphan branch name to create. Required for
#                          non-dry-run mode.
#   --commit-message MSG   Commit message for the orphan commit. Default
#                          is a generic template.
#   --config PATH          .scrub-targets config path. Default: ./.scrub-targets
#   --allow-non-main       Permit running when current branch is NOT main
#                          or master (default aborts for safety).
#   --help                 This help.

set -uo pipefail

RED=$'\033[0;31m'
YELLOW=$'\033[0;33m'
GREEN=$'\033[0;32m'
BLUE=$'\033[0;34m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

# ---------------------------------------------------------------------
# Config defaults + arg parsing
# ---------------------------------------------------------------------

TB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$TB_DIR"

CONFIG_FILE="$TB_DIR/.scrub-targets"
TARGET_BRANCH=""
COMMIT_MESSAGE=""
DRY_RUN=1
ALLOW_NON_MAIN=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            shift
            ;;
        --target-branch)
            TARGET_BRANCH="$2"
            DRY_RUN=0
            shift 2
            ;;
        --commit-message)
            COMMIT_MESSAGE="$2"
            shift 2
            ;;
        --config)
            CONFIG_FILE="$2"
            shift 2
            ;;
        --allow-non-main)
            ALLOW_NON_MAIN=1
            shift
            ;;
        --help|-h)
            sed -n '1,30p' "${BASH_SOURCE[0]}" | sed 's/^# //; s/^#//'
            exit 0
            ;;
        *)
            echo "${RED}Unknown argument: $1${RESET}" >&2
            echo "Try: $0 --help" >&2
            exit 2
            ;;
    esac
done

info()  { echo "${BLUE}$*${RESET}"; }
warn()  { echo "${YELLOW}[warn]  $*${RESET}"; }
ok()    { echo "${GREEN}  ✓ $*${RESET}"; }
fail()  { echo "${RED}  ✗ $*${RESET}" >&2; }
step()  { echo ""; echo "${BOLD}==> $*${RESET}"; }

die() {
    fail "$*"
    echo ""
    echo "${RED}${BOLD}Aborted.${RESET}"
    exit 1
}

# ---------------------------------------------------------------------
# Banner
# ---------------------------------------------------------------------

cat <<'BANNER'
================================================================
   publish-redacted.sh — orphan-branch publication tool
================================================================
BANNER

if [[ "$DRY_RUN" -eq 1 ]]; then
    info "Mode: --dry-run (no branch will be created)"
else
    info "Mode: --target-branch $TARGET_BRANCH"
fi

# ---------------------------------------------------------------------
# R1 — config load
# ---------------------------------------------------------------------

step "Load scrub-targets config"

if [[ ! -f "$CONFIG_FILE" ]]; then
    die "Config file not found: $CONFIG_FILE"
fi

# Read patterns: non-empty, non-comment lines
mapfile -t PATTERNS < <(grep -vE '^\s*(#|$)' "$CONFIG_FILE")

if [[ "${#PATTERNS[@]}" -eq 0 ]]; then
    die "No patterns loaded from $CONFIG_FILE (all lines commented or blank)"
fi

ok "Loaded ${#PATTERNS[@]} pattern(s) from $(realpath --relative-to="$PWD" "$CONFIG_FILE")"

# ---------------------------------------------------------------------
# R2 — scrub-target grep sweep across tracked files
# ---------------------------------------------------------------------

step "Pre-flight check: verify working tree is scrubbed"

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    die "Not inside a git working tree."
fi

# Collect tracked files (git ls-files; exclude .scrub-targets and
# scripts/publish-redacted.sh themselves — they legitimately contain
# the scrub patterns as DATA).
SELF_SCRIPT="scripts/publish-redacted.sh"
SELF_CONFIG=".scrub-targets"

sweep_hits=0
> /tmp/publish-redacted.hits.$$

for pattern in "${PATTERNS[@]}"; do
    # Search tracked files; ignore self-script + self-config
    while IFS= read -r line; do
        [[ -z "$line" ]] && continue
        # line format: path:lineno:match
        hit_path=$(echo "$line" | cut -d: -f1)
        # Skip self-references (the tool and its config legitimately
        # carry the patterns)
        if [[ "$hit_path" == "$SELF_SCRIPT" ]] || [[ "$hit_path" == "$SELF_CONFIG" ]]; then
            continue
        fi
        echo "  pattern: $pattern" >> /tmp/publish-redacted.hits.$$
        echo "    $line" >> /tmp/publish-redacted.hits.$$
        sweep_hits=$((sweep_hits + 1))
    done < <(git grep -n -E "$pattern" 2>/dev/null || true)
done

if [[ "$sweep_hits" -gt 0 ]]; then
    fail "Found $sweep_hits leak-term match(es) in tracked files:"
    echo ""
    cat /tmp/publish-redacted.hits.$$ >&2
    rm -f /tmp/publish-redacted.hits.$$
    echo ""
    echo "${RED}Working tree is NOT clean. Scrub those occurrences${RESET}"
    echo "${RED}(or update .scrub-targets if the matches are legitimate)${RESET}"
    echo "${RED}before publishing.${RESET}"
    exit 1
fi
rm -f /tmp/publish-redacted.hits.$$
ok "Scrub-target grep sweep clean"

# ---------------------------------------------------------------------
# R3 — working tree must be committed (no uncommitted changes)
# ---------------------------------------------------------------------

if [[ -n "$(git status --porcelain)" ]]; then
    fail "Uncommitted changes in working tree:"
    git status --short >&2
    echo ""
    die "Commit or stash changes before publishing."
fi
ok "No uncommitted changes"

# ---------------------------------------------------------------------
# R4 — current branch sanity check
# ---------------------------------------------------------------------

CURRENT_BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null || echo "DETACHED")
if [[ "$CURRENT_BRANCH" != "main" && "$CURRENT_BRANCH" != "master" ]]; then
    if [[ "$ALLOW_NON_MAIN" -ne 1 ]]; then
        die "Current branch is '$CURRENT_BRANCH', not main/master. Pass --allow-non-main to override."
    fi
    warn "Current branch is '$CURRENT_BRANCH' (--allow-non-main set; proceeding)"
else
    ok "On branch: $CURRENT_BRANCH"
fi

CURRENT_SHA=$(git rev-parse HEAD)
ok "Source commit: $CURRENT_SHA"

# ---------------------------------------------------------------------
# R5 — pre-flight report
# ---------------------------------------------------------------------

step "Pre-flight report"

TRACKED_COUNT=$(git ls-files | wc -l)
info "  Tracked files that would be published: $TRACKED_COUNT"
info "  Config file:                           $(realpath --relative-to="$PWD" "$CONFIG_FILE")"
info "  Patterns checked:                      ${#PATTERNS[@]}"
info "  Current branch:                        $CURRENT_BRANCH"
info "  Source commit:                         $CURRENT_SHA"

# ---------------------------------------------------------------------
# Dry-run exit
# ---------------------------------------------------------------------

if [[ "$DRY_RUN" -eq 1 ]]; then
    echo ""
    echo "${GREEN}${BOLD}Dry-run complete. Working tree is clean and ready to publish.${RESET}"
    echo ""
    echo "To create the redacted orphan branch:"
    echo "  $0 --target-branch <name> --commit-message \"<message>\""
    echo ""
    exit 0
fi

# ---------------------------------------------------------------------
# R6 — orphan branch creation
# ---------------------------------------------------------------------

step "Create orphan branch: $TARGET_BRANCH"

# Check if the branch already exists
if git rev-parse --verify --quiet "refs/heads/$TARGET_BRANCH" >/dev/null; then
    warn "Branch '$TARGET_BRANCH' already exists."
    echo -n "Overwrite? [y/N]: "
    read -r confirm
    if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
        die "Aborted — branch '$TARGET_BRANCH' preserved."
    fi
    git branch -D "$TARGET_BRANCH" 2>/dev/null || true
    ok "Deleted existing branch '$TARGET_BRANCH'"
fi

# Default commit message if not supplied
if [[ -z "$COMMIT_MESSAGE" ]]; then
    COMMIT_MESSAGE="Initial release

Redacted publication of $(basename "$TB_DIR") produced by
scripts/publish-redacted.sh (TB-US-108) on $(date -Iseconds).

Source commit (local, not public): $CURRENT_SHA"
fi

# Create the orphan branch
if ! git checkout --orphan "$TARGET_BRANCH" >/dev/null 2>&1; then
    die "git checkout --orphan '$TARGET_BRANCH' failed"
fi
ok "Orphan branch '$TARGET_BRANCH' checked out"

# ---------------------------------------------------------------------
# R7 — single initial commit
# ---------------------------------------------------------------------

# When you --orphan, the staging area still has the previous branch's
# tree. All files are already "new" (no history). Commit them.
if ! git commit -m "$COMMIT_MESSAGE" >/dev/null 2>&1; then
    # If that fails, try again with --allow-empty (shouldn't be
    # needed in practice since tracked files exist)
    fail "git commit failed. Restoring to source branch..."
    git checkout "$CURRENT_BRANCH" >/dev/null 2>&1 || true
    die "Could not create orphan commit."
fi

NEW_SHA=$(git rev-parse HEAD)
ok "Orphan commit created: $NEW_SHA"

# ---------------------------------------------------------------------
# R8 — post-commit report
# ---------------------------------------------------------------------

step "Post-commit report"

info "  New branch:    $TARGET_BRANCH"
info "  New commit:    $NEW_SHA"
info "  File count:    $(git ls-tree -r HEAD --name-only | wc -l)"
info "  Author:        $(git log -1 --format='%an <%ae>')"
info "  Date:          $(git log -1 --format='%ad' --date=iso)"
echo ""
info "Branches now in this repo:"
git branch | sed 's/^/  /'
echo ""

# Switch back to the source branch so the operator isn't stuck on orphan
if git rev-parse --verify --quiet "refs/heads/$CURRENT_BRANCH" >/dev/null; then
    git checkout "$CURRENT_BRANCH" >/dev/null 2>&1
    ok "Switched back to '$CURRENT_BRANCH' (orphan branch preserved)"
fi

# ---------------------------------------------------------------------
# R9 — publication guidance
# ---------------------------------------------------------------------

echo ""
echo "================================================================"
echo "${GREEN}${BOLD}Redacted branch ready.${RESET}"
echo "================================================================"
echo ""
echo "${BOLD}To review:${RESET}"
echo "  git log $TARGET_BRANCH --oneline"
echo "  git diff $TARGET_BRANCH..$CURRENT_BRANCH --stat"
echo ""
echo "${BOLD}To publish to a fresh public remote:${RESET}"
echo "  git remote add <remote-name> <remote-url>"
echo "  git push <remote-name> $TARGET_BRANCH:main"
echo ""
echo "${YELLOW}The push step is NOT automated. Review the orphan branch first.${RESET}"
echo ""
