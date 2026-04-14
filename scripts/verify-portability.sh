#!/usr/bin/env bash
# verify-portability.sh — fail if canonical docs drift back into adapter-specific syntax,
# if learning docs drift into shadow policy, and if Cursor shims stop being thin pointer adapters.

set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_DIR"

CANONICAL_FILES=(
  "AGENTS.md"
  "README.md"
  docs/*.md
  docs/rfcs/*.md
  lessons/*.md
  rules/*.md
  workflows/*.md
  checklists/*.md
  playbooks/*.md
  "templates/AGENTS.md.template"
  "templates/generic/AGENTS.md"
  "templates/java-spring-boot/AGENTS.md"
  "templates/python-fastapi/AGENTS.md"
)

# Intentionally excluded from canonical scanning:
# - `CLAUDE.md`
# - `tool-configs/**`
# Those paths are adapter assets by design and are audited separately where appropriate.

LEARNING_DOC_FILES=(
  docs/learn/*.md
  docs/learn/prs/*.md
)

CANONICAL_PATTERNS=(
  "@rules"
  "Claude Code"
  "/compact"
  "/clear"
  "Shift+Tab"
  "allowed-tools"
  "user-invocable"
  ".claude/skills"
  "ANTHROPIC_MODEL"
  "alwaysApply:"
)

CURSOR_ADAPTER_FILES=(
  "tool-configs/cursor/.cursorrules.example"
  tool-configs/cursor/templates/*/.cursor/rules/*.mdc
)

CURSOR_FIXED_PATTERNS=(
  "## Non-Negotiables"
  "## Quick Reminders"
  "## Wrong vs Right"
)

CURSOR_REGEX_PATTERNS=(
  '^- ALWAYS '
  '^- NEVER '
  '^```'
)

LEARNING_FIXED_PATTERNS=(
  "## Required Sections"
  "Do not "
  "Only turn "
  "Keep each "
  "Point back "
  "- Do not "
  "- Only turn "
  "- Keep each "
  "- Point back "
)

LEARNING_REGEX_PATTERNS=(
  '\bALWAYS\b'
  '\bNEVER\b'
  '\bMUST\b'
  '\bmust\b'
)

status=0

search_fixed_pattern() {
  local pattern="$1"
  shift

  if command -v rg >/dev/null 2>&1; then
    rg -n -H -F "$pattern" "$@"
  else
    grep -RnH -F -- "$pattern" "$@"
  fi
}

search_regex_pattern() {
  local pattern="$1"
  shift

  if command -v rg >/dev/null 2>&1; then
    rg -n -H -e "$pattern" "$@"
  else
    grep -RnEH -- "$pattern" "$@"
  fi
}

is_allowed_match() {
  local file="$1"
  local pattern="$2"

  if [[ "$pattern" == "Claude Code" && ( "$file" == "rules/git.md" || "$file" == */rules/git.md ) ]]; then
    return 0
  fi

  if [[ ( "$pattern" == "Claude Code" || "$pattern" == "/compact" || "$pattern" == "/clear" ) \
    && ( "$file" == "docs/research-notes.md" || "$file" == */docs/research-notes.md ) ]]; then
    return 0
  fi

  return 1
}

run_canonical_scan() {
  local output_file="$1"
  shift
  local pattern
  local match
  local file
  local pattern_failed=0

  echo "Checking canonical files for adapter-specific syntax..."

  for pattern in "${CANONICAL_PATTERNS[@]}"; do
    : > "$output_file"
    if search_fixed_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        file="${match%%:*}"
        if is_allowed_match "$file" "$pattern"; then
          continue
        fi
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Forbidden pattern found: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done
}

self_test_canonical() {
  local tmpdir="$1"
  local tmpout="$2"

  mkdir -p "$tmpdir/docs" "$tmpdir/playbooks" "$tmpdir/rules"

  printf '%s\n' 'portable content only' > "$tmpdir/docs/good.md"
  status=0
  run_canonical_scan "$tmpout" "$tmpdir/docs/good.md"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: clean file triggered a violation"
    return 1
  fi

  printf '%s\n' '/compact Focus on current task' > "$tmpdir/playbooks/bad.md"
  status=0
  run_canonical_scan "$tmpout" "$tmpdir/playbooks/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: forbidden token was not detected"
    return 1
  fi

  printf '%s\n' 'alwaysApply: true' > "$tmpdir/docs/bad-cursor-frontmatter.md"
  status=0
  run_canonical_scan "$tmpout" "$tmpdir/docs/bad-cursor-frontmatter.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: Cursor frontmatter token was not detected"
    return 1
  fi

  printf '%s\n' 'NEVER include Generated with Claude Code in commit messages.' > "$tmpdir/rules/git.md"
  status=0
  run_canonical_scan "$tmpout" "$tmpdir/rules/git.md"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: allowlisted rules/git.md match was not ignored"
    return 1
  fi

  return 0
}

run_learning_doc_audit() {
  local output_file="$1"
  shift
  local pattern
  local match
  local pattern_failed=0

  echo "Checking learning docs for shadow-policy drift..."

  for pattern in "${LEARNING_FIXED_PATTERNS[@]}"; do
    : > "$output_file"
    if search_fixed_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Learning docs should stay descriptive. Found forbidden phrase: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done

  for pattern in "${LEARNING_REGEX_PATTERNS[@]}"; do
    : > "$output_file"
    if search_regex_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Learning docs should stay descriptive. Found forbidden policy token: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done
}

self_test_learning_audit() {
  local tmpdir="$1"
  local tmpout="$2"

  mkdir -p "$tmpdir/docs/learn/prs"

  printf '%s\n' 'This note links back to real files and stays descriptive.' > "$tmpdir/docs/learn/good.md"
  status=0
  run_learning_doc_audit "$tmpout" "$tmpdir/docs/learn/good.md"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: descriptive learning doc triggered a violation"
    return 1
  fi

  printf '%s\n' 'Do not invent stories.' > "$tmpdir/docs/learn/bad.md"
  status=0
  run_learning_doc_audit "$tmpout" "$tmpdir/docs/learn/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: learning-doc policy phrase was not detected"
    return 1
  fi

  printf '%s\n' 'This explainer must define policy.' > "$tmpdir/docs/learn/prs/bad.md"
  status=0
  run_learning_doc_audit "$tmpout" "$tmpdir/docs/learn/prs/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: lowercase must token was not detected"
    return 1
  fi

  return 0
}

run_cursor_adapter_audit() {
  local output_file="$1"
  shift
  local pattern
  local match
  local pattern_failed=0

  echo "Checking Cursor adapter shims for duplicated procedural content..."

  for pattern in "${CURSOR_FIXED_PATTERNS[@]}"; do
    : > "$output_file"
    if search_fixed_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Cursor shim should stay pointer-only. Found forbidden section: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done

  for pattern in "${CURSOR_REGEX_PATTERNS[@]}"; do
    : > "$output_file"
    if search_regex_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Cursor shim should stay pointer-only. Found forbidden pattern: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done
}

self_test_cursor_audit() {
  local tmpdir="$1"
  local tmpout="$2"

  mkdir -p "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules"

  cat > "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/good.mdc" <<'EOF'
---
description: Pointer shim
alwaysApply: true
---

Read `rules/demo.md` before editing this area.
Use `playbooks/review.md` before finalizing changes.
Do not treat this file as a standalone rule source.
EOF

  status=0
  run_cursor_adapter_audit "$tmpout" "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/good.mdc"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: clean Cursor pointer shim triggered a violation"
    return 1
  fi

  cat > "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/bad.mdc" <<'EOF'
---
description: Bad shim
alwaysApply: true
---

## Wrong vs Right
- ALWAYS use record types here.
EOF

  status=0
  run_cursor_adapter_audit "$tmpout" "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/bad.mdc"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: duplicated Cursor rule content was not detected"
    return 1
  fi

  return 0
}

self_test() {
  local tmpdir
  local tmpout

  tmpdir="$(mktemp -d)"
  tmpout="$(mktemp)"
  if ! self_test_canonical "$tmpdir" "$tmpout"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi
  if ! self_test_learning_audit "$tmpdir" "$tmpout"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi
  if ! self_test_cursor_audit "$tmpdir" "$tmpout"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi

  rm -rf "$tmpdir" "$tmpout"
  echo "Portability and adapter audit self-test passed."
  exit 0
}

run_default() {
  local tmp_output
  tmp_output="$(mktemp)"
  status=0
  run_canonical_scan "$tmp_output" "${CANONICAL_FILES[@]}"
  run_learning_doc_audit "$tmp_output" "${LEARNING_DOC_FILES[@]}"
  run_cursor_adapter_audit "$tmp_output" "${CURSOR_ADAPTER_FILES[@]}"
  rm -f "$tmp_output"

  if [[ $status -eq 0 ]]; then
    echo "Portability and adapter audit passed."
  fi

  exit $status
}

run_adapter_only() {
  local tmp_output
  tmp_output="$(mktemp)"
  status=0
  run_cursor_adapter_audit "$tmp_output" "${CURSOR_ADAPTER_FILES[@]}"
  rm -f "$tmp_output"

  if [[ $status -eq 0 ]]; then
    echo "Cursor adapter audit passed."
  fi

  exit $status
}

case "${1:-}" in
  --self-test)
    self_test
    ;;
  --adapter-audit)
    run_adapter_only
    ;;
  "")
    run_default
    ;;
  *)
    echo "Usage: $0 [--self-test|--adapter-audit]"
    exit 2
    ;;
esac
