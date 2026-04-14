#!/usr/bin/env bash
# sync.sh — Update this repo and check managed symlinks in linked projects.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIBP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

MODE="update-self"
TARGET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; MODE="verify-target"; shift 2 ;;
    --check-all) MODE="check-all"; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

update_self() {
  echo "Updating AIBestPractice from git..."
  cd "$AIBP_DIR"

  if git diff --quiet && git diff --cached --quiet; then
    git pull --ff-only
    echo "Updated to: $(git log -1 --oneline)"
  else
    echo "Warning: uncommitted changes in AIBestPractice. Skipping git pull."
    echo "Commit or stash your changes, then run sync again."
    exit 1
  fi
}

verify_symlinks() {
  local dir="$1"
  local managed_roots=(
    "$dir/rules"
    "$dir/playbooks"
    "$dir/checklists"
    "$dir/workflows"
    "$dir/.claude"
    "$dir/.cursor"
  )
  local dead_count=0
  local root
  local link

  echo "Checking managed symlinks in: $dir"

  for root in "${managed_roots[@]}"; do
    [[ -d "$root" ]] || continue
    while IFS= read -r -d '' link; do
      if [[ ! -e "$link" ]]; then
        echo "  DEAD SYMLINK: $link -> $(readlink "$link")"
        dead_count=$((dead_count + 1))
      fi
    done < <(find "$root" -type l -print0 2>/dev/null)
  done

  if [[ $dead_count -eq 0 ]]; then
    echo "  All managed symlinks OK."
  else
    echo "  Found $dead_count dead symlink(s). Re-run apply.sh to fix."
    return 1
  fi
}

check_all() {
  echo "Searching for projects with linked AIBestPractice files in ~/..."
  find ~ -maxdepth 5 -name AGENTS.md -type f 2>/dev/null | while read -r agents_file; do
    local project_dir
    project_dir="$(dirname "$agents_file")"

    if find "$project_dir/rules" -maxdepth 1 -type l 2>/dev/null | grep -q . \
      || find "$project_dir/playbooks" -maxdepth 1 -type l 2>/dev/null | grep -q .; then
      echo "  Found: $project_dir"
      verify_symlinks "$project_dir" || true
    fi
  done
}

case "$MODE" in
  update-self)
    update_self
    verify_symlinks "$AIBP_DIR"
    echo ""
    echo "Sync complete. To verify a linked project, run:"
    echo "  ./scripts/sync.sh --target /path/to/project"
    ;;
  verify-target)
    if [[ ! -d "$TARGET" ]]; then
      echo "Error: target directory not found: $TARGET"
      exit 1
    fi
    verify_symlinks "$TARGET"
    ;;
  check-all)
    check_all
    ;;
esac
