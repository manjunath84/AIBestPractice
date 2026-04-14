#!/usr/bin/env bash
# apply.sh — Emit the portable AIBestPractice core plus selected tool adapters.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIBP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
STACK=""
TOOL="claude-code"
USE_COPY=false
DRY_RUN=false
CONFLICT_COUNT=0

usage() {
  cat <<'EOF'
Usage:
  ./scripts/apply.sh --target /path/to/project --stack java-spring-boot --tool claude-code

Options:
  --target DIR    Target project directory (required)
  --stack STACK   java-spring-boot | python-fastapi | generic (required)
  --tool TOOL     claude-code | cursor | codex | all (default: claude-code)
  --copy          Copy managed files instead of symlinking them
  --dry-run       Print what would be done without changing files
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --stack) STACK="$2"; shift 2 ;;
    --tool) TOOL="$2"; shift 2 ;;
    --copy) USE_COPY=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1"; usage; exit 1 ;;
  esac
done

if [[ -z "$TARGET" || -z "$STACK" ]]; then
  usage
  exit 1
fi

case "$STACK" in
  java-spring-boot|python-fastapi|generic) ;;
  *)
    echo "Error: unknown stack '$STACK'"
    exit 1
    ;;
esac

case "$TOOL" in
  claude-code|cursor|codex|all) ;;
  *)
    echo "Error: unknown tool '$TOOL'"
    exit 1
    ;;
esac

if [[ ! -d "$TARGET" ]]; then
  echo "Error: target directory does not exist: $TARGET"
  exit 1
fi

TARGET="$(cd "$TARGET" && pwd)"

supports_tool() {
  [[ "$TOOL" == "all" || "$TOOL" == "$1" ]]
}

link_or_copy_file() {
  local src="$1"
  local dst="$2"
  local dst_dir
  dst_dir="$(dirname "$dst")"

  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] $([ "$USE_COPY" = true ] && echo 'copy' || echo 'symlink'): $src -> $dst"
    return
  fi

  if [[ -L "$dst" ]]; then
    if [[ "$(readlink "$dst")" != "$src" ]]; then
      echo "[conflict] $dst links to a different source: $(readlink "$dst")"
      CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
      return
    fi
  elif [[ -e "$dst" ]]; then
    if ! cmp -s "$src" "$dst"; then
      echo "[conflict] $dst exists and differs from managed source; not overwritten"
      CONFLICT_COUNT=$((CONFLICT_COUNT + 1))
      return
    fi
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

copy_if_missing() {
  local src="$1"
  local dst="$2"
  local label="$3"

  if [[ -e "$dst" || -L "$dst" ]]; then
    echo "[exists]  $dst (not overwritten)"
    return
  fi

  if [[ "$DRY_RUN" == true ]]; then
    echo "[DRY-RUN] create: $dst from $src ($label)"
    return
  fi

  mkdir -p "$(dirname "$dst")"
  cp "$src" "$dst"
  echo "[created] $dst ($label)"
}

warn_on_portable_root_dirs() {
  local dir
  local path

  for dir in rules playbooks checklists workflows; do
    path="$TARGET/$dir"
    if [[ -d "$path" ]] && find "$path" -mindepth 1 -maxdepth 1 -print -quit | grep -q .; then
      echo "[warning] $path already exists. Conflicting files will be preserved and reported."
    fi
  done
}

emit_markdown_dir() {
  local src_dir="$1"
  local dst_dir="$2"
  local file

  for file in "$src_dir"/*.md; do
    [[ -e "$file" ]] || continue
    link_or_copy_file "$file" "$dst_dir/$(basename "$file")"
  done
}

emit_rules() {
  local rules_dst="$TARGET/rules"
  local template_dir
  local universal_rules=(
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
  local rule

  for rule in "${universal_rules[@]}"; do
    link_or_copy_file "$AIBP_DIR/rules/$rule" "$rules_dst/$rule"
  done

  case "$STACK" in
    java-spring-boot)
      link_or_copy_file "$AIBP_DIR/rules/java.md" "$rules_dst/java.md"
      link_or_copy_file "$AIBP_DIR/rules/spring-boot.md" "$rules_dst/spring-boot.md"
      template_dir="$AIBP_DIR/templates/java-spring-boot"
      ;;
    python-fastapi)
      link_or_copy_file "$AIBP_DIR/rules/python.md" "$rules_dst/python.md"
      link_or_copy_file "$AIBP_DIR/rules/fastapi.md" "$rules_dst/fastapi.md"
      template_dir="$AIBP_DIR/templates/python-fastapi"
      ;;
    generic)
      template_dir="$AIBP_DIR/templates/generic"
      ;;
  esac

  copy_if_missing "$template_dir/AGENTS.md" "$TARGET/AGENTS.md" "canonical project context"
}

emit_portable_docs() {
  emit_markdown_dir "$AIBP_DIR/playbooks" "$TARGET/playbooks"
  emit_markdown_dir "$AIBP_DIR/checklists" "$TARGET/checklists"
  emit_markdown_dir "$AIBP_DIR/workflows" "$TARGET/workflows"
}

emit_claude_adapter() {
  local template="$AIBP_DIR/tool-configs/claude-code/templates/$STACK/CLAUDE.md"
  local cmd
  local hook
  local skill_dir
  local skill_name

  copy_if_missing "$template" "$TARGET/CLAUDE.md" "Claude adapter"

  for cmd in "$AIBP_DIR/tool-configs/claude-code/commands"/*.md; do
    [[ -e "$cmd" ]] || continue
    link_or_copy_file "$cmd" "$TARGET/.claude/commands/ai-best-practice/$(basename "$cmd")"
  done

  for skill_dir in "$AIBP_DIR/tool-configs/claude-code/skills"/*; do
    [[ -d "$skill_dir" ]] || continue
    skill_name="$(basename "$skill_dir")"
    link_or_copy_file "${skill_dir%/}/SKILL.md" "$TARGET/.claude/skills/$skill_name/SKILL.md"
  done

  for hook in "$AIBP_DIR/tool-configs/claude-code/hooks"/*.json; do
    [[ -e "$hook" ]] || continue
    link_or_copy_file "$hook" "$TARGET/.claude/hooks/$(basename "$hook")"
  done

  link_or_copy_file \
    "$AIBP_DIR/tool-configs/claude-code/settings.json.example" \
    "$TARGET/.claude/settings.json.example"
  link_or_copy_file \
    "$AIBP_DIR/tool-configs/claude-code/output-styles/concise.md" \
    "$TARGET/.claude/output-styles/concise.md"
}

emit_cursor_adapter() {
  local rules_dir="$AIBP_DIR/tool-configs/cursor/templates/$STACK/.cursor/rules"
  local rule

  copy_if_missing \
    "$AIBP_DIR/tool-configs/cursor/.cursorrules.example" \
    "$TARGET/.cursorrules" \
    "Cursor adapter"

  if [[ -d "$rules_dir" ]]; then
    for rule in "$rules_dir"/*.mdc; do
      [[ -e "$rule" ]] || continue
      link_or_copy_file "$rule" "$TARGET/.cursor/rules/$(basename "$rule")"
    done
  fi
}

emit_codex_adapter() {
  echo "[info]    codex uses AGENTS.md directly; no extra adapter files emitted"
}

echo "============================"
echo " AIBestPractice Apply"
echo "============================"
echo " Source:   $AIBP_DIR"
echo " Target:   $TARGET"
echo " Stack:    $STACK"
echo " Tool(s):  $TOOL"
echo " Mode:     $([ "$USE_COPY" = true ] && echo 'copy' || echo 'symlink')"
echo " Dry-run:  $DRY_RUN"
echo "----------------------------"

warn_on_portable_root_dirs

emit_rules
emit_portable_docs

if supports_tool claude-code; then
  emit_claude_adapter
fi

if supports_tool cursor; then
  emit_cursor_adapter
fi

if supports_tool codex; then
  emit_codex_adapter
fi

if [[ $CONFLICT_COUNT -gt 0 ]]; then
  echo "----------------------------"
  echo " Found $CONFLICT_COUNT conflict(s). Existing files were preserved."
  echo " Resolve the reported conflicts and re-run apply.sh."
  exit 1
fi

echo "----------------------------"
echo " Done."
echo ""
echo " Next steps:"
echo "  1. Fill in the project-specific sections in $TARGET/AGENTS.md"
echo "  2. Review any emitted adapter files for the tools you selected"
echo "  3. Start with $TARGET/playbooks/plan.md for your first scoped change"
