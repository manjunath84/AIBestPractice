#!/usr/bin/env bash
# apply.sh — Symlink or copy AIBestPractice rules into a target project.
# Works on macOS (zsh/bash) and Linux (bash).
#
# Usage:
#   ./scripts/apply.sh --target /path/to/project --stack java-spring-boot
#   ./scripts/apply.sh --target /path/to/project --stack python-fastapi
#   ./scripts/apply.sh --target /path/to/project --stack generic
#   ./scripts/apply.sh --target /path/to/project --stack java-spring-boot --copy
#
# Options:
#   --target DIR    Target project directory (required)
#   --stack STACK   Stack: java-spring-boot | python-fastapi | generic (required)
#   --copy          Copy files instead of symlinking (default: symlink)
#   --dry-run       Print what would be done without doing it

set -euo pipefail

# Directory of this script (works on macOS and Linux)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIBP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
STACK=""
USE_COPY=false
DRY_RUN=false

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --stack)  STACK="$2";  shift 2 ;;
    --copy)   USE_COPY=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# Validate required arguments
if [[ -z "$TARGET" ]]; then
  echo "Error: --target is required"
  echo "Usage: $0 --target /path/to/project --stack java-spring-boot"
  exit 1
fi

if [[ -z "$STACK" ]]; then
  echo "Error: --stack is required (java-spring-boot | python-fastapi | generic)"
  exit 1
fi

if [[ ! -d "$TARGET" ]]; then
  echo "Error: target directory does not exist: $TARGET"
  exit 1
fi

# Resolve absolute path of target
TARGET="$(cd "$TARGET" && pwd)"

echo "============================"
echo " AIBestPractice Apply"
echo "============================"
echo " Source:  $AIBP_DIR"
echo " Target:  $TARGET"
echo " Stack:   $STACK"
echo " Mode:    $([ "$USE_COPY" = true ] && echo 'copy' || echo 'symlink')"
echo " Dry-run: $DRY_RUN"
echo "----------------------------"

# Helper: link or copy a file
link_file() {
  local src="$1"
  local dst="$2"
  local dst_dir
  dst_dir="$(dirname "$dst")"

  if [[ "$DRY_RUN" = true ]]; then
    echo "[DRY-RUN] $([ "$USE_COPY" = true ] && echo 'copy' || echo 'symlink'): $src -> $dst"
    return
  fi

  mkdir -p "$dst_dir"

  if [[ "$USE_COPY" = true ]]; then
    cp "$src" "$dst"
    echo "[copy]    $dst"
  else
    ln -sf "$src" "$dst"
    echo "[symlink] $dst -> $src"
  fi
}

# Create .claude/rules directory in target
RULES_DST="$TARGET/.claude/rules"
[[ "$DRY_RUN" = false ]] && mkdir -p "$RULES_DST"

# Universal rules — apply to every stack
UNIVERSAL_RULES=(
  "general.md"
  "security.md"
  "testing-unit.md"
  "testing-integration.md"
  "testing-general.md"
  "api-design.md"
  "database.md"
  "git.md"
  "code-review.md"
  "documentation.md"
  "performance.md"
)

for rule in "${UNIVERSAL_RULES[@]}"; do
  link_file "$AIBP_DIR/rules/$rule" "$RULES_DST/$rule"
done

# Stack-specific rules
case "$STACK" in
  java-spring-boot)
    link_file "$AIBP_DIR/rules/java.md"        "$RULES_DST/java.md"
    link_file "$AIBP_DIR/rules/spring-boot.md" "$RULES_DST/spring-boot.md"
    TEMPLATE_DIR="$AIBP_DIR/templates/java-spring-boot"
    ;;
  python-fastapi)
    link_file "$AIBP_DIR/rules/python.md"  "$RULES_DST/python.md"
    link_file "$AIBP_DIR/rules/fastapi.md" "$RULES_DST/fastapi.md"
    TEMPLATE_DIR="$AIBP_DIR/templates/python-fastapi"
    ;;
  generic)
    TEMPLATE_DIR="$AIBP_DIR/templates/generic"
    ;;
  *)
    echo "Error: unknown stack '$STACK'. Use: java-spring-boot | python-fastapi | generic"
    exit 1
    ;;
esac

# Link commands
COMMANDS_DST="$TARGET/.claude/commands/ai-best-practice"
for cmd in "$AIBP_DIR/commands/"*.md; do
  cmd_name="$(basename "$cmd")"
  link_file "$cmd" "$COMMANDS_DST/$cmd_name"
done

# Link skills
for skill_dir in "$AIBP_DIR/skills"/*/; do
  skill_name="$(basename "$skill_dir")"
  SKILL_DST="$TARGET/.claude/skills/$skill_name"
  [[ "$DRY_RUN" = false ]] && mkdir -p "$SKILL_DST"
  link_file "$skill_dir/SKILL.md" "$SKILL_DST/SKILL.md"
done

# Copy CLAUDE.md template only if none exists
CLAUDE_MD="$TARGET/CLAUDE.md"
if [[ ! -f "$CLAUDE_MD" ]]; then
  if [[ "$DRY_RUN" = false ]]; then
    cp "$TEMPLATE_DIR/CLAUDE.md" "$CLAUDE_MD"
    echo "[created] $CLAUDE_MD (from template — fill in WHAT/WHY/HOW sections)"
  else
    echo "[DRY-RUN] create: $CLAUDE_MD from $TEMPLATE_DIR/CLAUDE.md"
  fi
else
  echo "[exists]  $CLAUDE_MD (not overwritten — review manually for gaps)"
fi

# Copy AGENTS.md template only if none exists
AGENTS_MD="$TARGET/AGENTS.md"
if [[ ! -f "$AGENTS_MD" ]]; then
  if [[ "$DRY_RUN" = false ]]; then
    cp "$AIBP_DIR/templates/AGENTS.md.template" "$AGENTS_MD"
    echo "[created] $AGENTS_MD (from template — fill in project details)"
  else
    echo "[DRY-RUN] create: $AGENTS_MD"
  fi
else
  echo "[exists]  $AGENTS_MD (not overwritten)"
fi

echo "----------------------------"
echo " Done."
echo ""
echo " Next steps:"
echo "  1. Fill in the WHAT/WHY/HOW sections in $CLAUDE_MD"
echo "  2. Run: find $TARGET/.claude -xtype l  (check for dead symlinks)"
echo "  3. For existing projects: see workflows/retrofit-existing-project.md"
