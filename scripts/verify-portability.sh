#!/usr/bin/env bash
# verify-portability.sh — fail if portable policy docs drift into adapter syntax,
# routing docs drift away from RFC Decision 10, learning docs drift into shadow policy,
# thin adapters re-inflate, or tool decision records drift from the generator.

set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_DIR"

PORTABLE_POLICY_FILES=(
  "AGENTS.md"
  "README.md"
  "docs/operator-guide.md"
  "docs/rfcs/0001-portable-core-tool-adapters.md"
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

ROUTING_MODEL_FILES=(
  "AGENTS.md"
  "docs/operator-guide.md"
  "templates/AGENTS.md.template"
  "templates/generic/AGENTS.md"
  "templates/java-spring-boot/AGENTS.md"
  "templates/python-fastapi/AGENTS.md"
)

LEARNING_DOC_FILES=(
  docs/learn/*.md
  docs/learn/prs/*.md
)

CURSOR_ADAPTER_FILES=(
  "tool-configs/cursor/.cursorrules.example"
  tool-configs/cursor/templates/*/.cursor/rules/*.mdc
)

CLAUDE_POINTER_FILES=(
  "CLAUDE.md"
  "tool-configs/claude-code/templates/CLAUDE.md.template"
  tool-configs/claude-code/templates/*/CLAUDE.md
)

CLAUDE_COMMAND_FILES=(
  tool-configs/claude-code/commands/*.md
)

CLAUDE_SKILL_FILES=(
  tool-configs/claude-code/skills/*/SKILL.md
)

TOOL_DECISION_FILES=(
  "docs/tool-decisions/claude-code.md"
  "docs/tool-decisions/cursor.md"
  "docs/tool-decisions/codex.md"
)

PORTABLE_FIXED_PATTERNS=(
  "/compact"
  "/clear"
  "Shift+Tab"
  "allowed-tools"
  "user-invocable"
  "ANTHROPIC_MODEL"
  "alwaysApply:"
)

PORTABLE_REGEX_PATTERNS=(
  '@(AGENTS\.md|rules|playbooks|workflows|checklists|lessons)\b'
  '\.claude/(commands|skills|hooks|settings|output-styles)\b'
)

LEARNING_FIXED_PATTERNS=(
  "## Required Sections"
)

LEARNING_REGEX_PATTERNS=(
  '\bALWAYS\b'
  '\bNEVER\b'
  '\bMUST\b'
)

CURSOR_POINTER_REGEX='^(#{1,6} .+|.*(AGENTS\.md|rules/|playbooks/|workflows/|checklists/|standalone rule source).*)$'
CLAUDE_POINTER_REGEX='^(#{1,6} .+|.*(AGENTS\.md|rules/|playbooks/|workflows/|checklists/|docs/operator-guide\.md|tool-configs/claude-code/|\.claude/|metadata|adapter for).*)$'

TOOL_DECISION_REQUIRED_HEADINGS=(
  "## Tool"
  "## Proposed Loading Tier"
  "## Discovery Model"
  "## Adapter Files"
  "## Evaluation Checklist"
  "## Decision"
  "## Why This Is Safe"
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

collect_nonempty_body_lines() {
  local file="$1"

  awk '
    NR == 1 && $0 == "---" { in_frontmatter = 1; next }
    in_frontmatter && $0 == "---" { in_frontmatter = 0; next }
    in_frontmatter { next }
    NF { print NR "\t" $0 }
  ' "$file"
}

count_nonempty_body_lines() {
  local file="$1"

  collect_nonempty_body_lines "$file" | wc -l | tr -d ' '
}

run_portable_scan() {
  local output_file="$1"
  shift
  local pattern
  local match
  local pattern_failed=0

  echo "Checking portable policy docs for adapter-specific syntax..."

  for pattern in "${PORTABLE_FIXED_PATTERNS[@]}"; do
    : > "$output_file"
    if search_fixed_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Forbidden fixed pattern found: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done

  for pattern in "${PORTABLE_REGEX_PATTERNS[@]}"; do
    : > "$output_file"
    if search_regex_pattern "$pattern" "$@" >"$output_file" 2>/dev/null; then
      pattern_failed=0
      while IFS= read -r match; do
        [[ -n "$match" ]] || continue
        if [[ $pattern_failed -eq 0 ]]; then
          echo "Forbidden regex pattern found: $pattern"
          pattern_failed=1
        fi
        echo "$match"
        status=1
      done < "$output_file"
    fi
  done
}

self_test_portable() {
  local tmpdir="$1"
  local tmpout="$2"

  mkdir -p "$tmpdir/docs"

  printf '%s\n' 'portable content only' > "$tmpdir/docs/good.md"
  status=0
  run_portable_scan "$tmpout" "$tmpdir/docs/good.md"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: clean file triggered a portability violation"
    return 1
  fi

  printf '%s\n' 'Use @playbooks/plan.md directly.' > "$tmpdir/docs/bad-import.md"
  status=0
  run_portable_scan "$tmpout" "$tmpdir/docs/bad-import.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: adapter-style @import was not detected"
    return 1
  fi

  printf '%s\n' '.claude/hooks/pre-commit-lint.json' > "$tmpdir/docs/bad-claude-path.md"
  status=0
  run_portable_scan "$tmpout" "$tmpdir/docs/bad-claude-path.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: raw .claude path was not detected"
    return 1
  fi

  printf '%s\n' 'alwaysApply: true' > "$tmpdir/docs/bad-cursor-frontmatter.md"
  status=0
  run_portable_scan "$tmpout" "$tmpdir/docs/bad-cursor-frontmatter.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: Cursor frontmatter token was not detected"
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

  printf '%s\n' 'ALWAYS explain the rule.' > "$tmpdir/docs/learn/bad.md"
  status=0
  run_learning_doc_audit "$tmpout" "$tmpdir/docs/learn/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: uppercase policy token was not detected"
    return 1
  fi

  printf '%s\n' '## Required Sections' > "$tmpdir/docs/learn/prs/bad.md"
  status=0
  run_learning_doc_audit "$tmpout" "$tmpdir/docs/learn/prs/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: template-policy heading was not detected"
    return 1
  fi

  return 0
}

run_pointer_file_audit() {
  local label="$1"
  local max_lines="$2"
  local allowed_regex="$3"
  shift 3
  local file
  local line
  local line_no
  local body_line_count

  for file in "$@"; do
    [[ -e "$file" ]] || continue

    body_line_count="$(count_nonempty_body_lines "$file")"
    if (( body_line_count > max_lines )); then
      echo "$label should stay thin. $file has $body_line_count non-empty body lines; max allowed is $max_lines."
      status=1
    fi

    while IFS=$'\t' read -r line_no line; do
      [[ -n "${line_no:-}" ]] || continue
      if [[ ! "$line" =~ $allowed_regex ]]; then
        echo "$label should stay pointer-only. Unexpected line in $file:$line_no"
        echo "  $line"
        status=1
      fi
    done < <(collect_nonempty_body_lines "$file")
  done
}

run_cursor_adapter_audit() {
  echo "Checking Cursor adapter shims for pointer-only structure..."
  run_pointer_file_audit "Cursor shim" 8 "$CURSOR_POINTER_REGEX" "${CURSOR_ADAPTER_FILES[@]}"
}

self_test_cursor_audit() {
  local tmpdir="$1"

  mkdir -p "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules"

  cat > "$tmpdir/tool-configs/cursor/.cursorrules.example" <<'EOF'
# .cursorrules

## Canonical Context
- Read `AGENTS.md` first.
- Then read the relevant files under `rules/` for the domain you are touching.
- Then use the relevant files under `playbooks/` and `checklists/` for the current task.
EOF

  status=0
  run_pointer_file_audit "Cursor shim" 8 "$CURSOR_POINTER_REGEX" "$tmpdir/tool-configs/cursor/.cursorrules.example"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: clean Cursor shim triggered a violation"
    return 1
  fi

  cat > "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/bad.mdc" <<'EOF'
---
description: Bad shim
alwaysApply: true
---

Keep the full rule body here instead of linking back.
EOF

  status=0
  run_pointer_file_audit "Cursor shim" 8 "$CURSOR_POINTER_REGEX" "$tmpdir/tool-configs/cursor/templates/demo/.cursor/rules/bad.mdc"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: inflated Cursor shim was not detected"
    return 1
  fi

  return 0
}

run_claude_adapter_audit() {
  echo "Checking Claude adapter shims for pointer-only structure..."
  run_pointer_file_audit "Claude root/template shim" 14 "$CLAUDE_POINTER_REGEX" "${CLAUDE_POINTER_FILES[@]}"
  run_pointer_file_audit "Claude command shim" 7 "$CLAUDE_POINTER_REGEX" "${CLAUDE_COMMAND_FILES[@]}"
  run_pointer_file_audit "Claude skill shim" 6 "$CLAUDE_POINTER_REGEX" "${CLAUDE_SKILL_FILES[@]}"
}

self_test_claude_audit() {
  local tmpdir="$1"

  mkdir -p "$tmpdir/tool-configs/claude-code/commands"

  cat > "$tmpdir/tool-configs/claude-code/commands/good.md" <<'EOF'
---
name: demo
description: Demo command
allowed-tools: Read
---

# /demo — Demo

This file only carries Claude slash-command metadata.

Use `@playbooks/plan.md` as the canonical procedure.
Read `@AGENTS.md` first.
EOF

  status=0
  run_pointer_file_audit "Claude command shim" 7 "$CLAUDE_POINTER_REGEX" "$tmpdir/tool-configs/claude-code/commands/good.md"
  if [[ $status -ne 0 ]]; then
    echo "Self-test failed: clean Claude shim triggered a violation"
    return 1
  fi

  cat > "$tmpdir/tool-configs/claude-code/commands/bad.md" <<'EOF'
---
name: bad
description: Bad command
allowed-tools: Read
---

# /bad — Bad

Write the implementation plan into docs/plans/demo.md before doing anything else.
EOF

  status=0
  run_pointer_file_audit "Claude command shim" 7 "$CLAUDE_POINTER_REGEX" "$tmpdir/tool-configs/claude-code/commands/bad.md"
  if [[ $status -eq 0 ]]; then
    echo "Self-test failed: inflated Claude shim was not detected"
    return 1
  fi

  return 0
}

extract_rfc_routing_section_paths() {
  local section_label="$1"

  awk -v section_label="$section_label" '
    /^### 10\. Routing model$/ { in_model = 1; next }
    in_model && /^### / { exit }
    !in_model { next }
    $0 == "- " section_label ":" { in_section = 1; next }
    in_section && /^- [A-Za-z]/ { exit }
    in_section && $0 ~ /`playbooks\/[^`]+`/ {
      line = $0
      sub(/^[^`]*`/, "", line)
      sub(/`.*/, "", line)
      print line
    }
  ' "docs/rfcs/0001-portable-core-tool-adapters.md"
}

extract_doc_routing_section_paths() {
  local file="$1"
  local start_heading="$2"
  local end_heading="$3"

  awk -v start_heading="$start_heading" -v end_heading="$end_heading" '
    $0 == start_heading { in_section = 1; next }
    in_section && end_heading != "" && $0 == end_heading { exit }
    in_section && end_heading == "" && /^## / { exit }
    in_section && $0 ~ /`playbooks\/[^`]+`/ {
      line = $0
      sub(/^[^`]*`/, "", line)
      sub(/`.*/, "", line)
      print line
    }
  ' "$file"
}

compare_routing_section() {
  local file="$1"
  local section_label="$2"
  local start_heading="$3"
  local end_heading="$4"
  local expected="$5"
  local actual

  actual="$(extract_doc_routing_section_paths "$file" "$start_heading" "$end_heading")"

  if [[ "$actual" != "$expected" ]]; then
    echo "Routing drift detected in $file ($section_label)"
    diff -u <(printf '%s\n' "$expected") <(printf '%s\n' "$actual") || true
    status=1
  fi
}

run_routing_drift_audit() {
  local expected_core
  local expected_helpers
  local expected_reference
  local file

  echo "Checking routing docs against RFC Decision 10..."

  expected_core="$(extract_rfc_routing_section_paths "Core routes")"
  expected_helpers="$(extract_rfc_routing_section_paths "Implementation helpers")"
  expected_reference="$(extract_rfc_routing_section_paths "Reference-only")"

  for file in "${ROUTING_MODEL_FILES[@]}"; do
    compare_routing_section "$file" "Core routes" "## Core Routes" "## Implementation Helpers" "$expected_core"
    compare_routing_section "$file" "Implementation helpers" "## Implementation Helpers" "## Reference-Only Playbooks" "$expected_helpers"
    compare_routing_section "$file" "Reference-only playbooks" "## Reference-Only Playbooks" "" "$expected_reference"
  done
}

assert_tool_decision_sections() {
  local file="$1"
  local heading

  for heading in "${TOOL_DECISION_REQUIRED_HEADINGS[@]}"; do
    if ! grep -qxF "$heading" "$file"; then
      echo "Tool decision record is missing required heading '$heading': $file"
      status=1
    fi
  done
}

tool_decision_stack() {
  local tool="$1"

  case "$tool" in
    cursor) echo "java-spring-boot" ;;
    *) echo "generic" ;;
  esac
}

extract_emitted_target_paths() {
  local tool="$1"
  local stack="$2"
  local tmpdir
  local output

  tmpdir="$(mktemp -d)"
  output="$(./scripts/apply.sh --target "$tmpdir" --stack "$stack" --tool "$tool" --dry-run)"
  rm -rf "$tmpdir"

  printf '%s\n' "$output" | awk -v target="$tmpdir" '
    /^\[DRY-RUN\] symlink: / {
      split($0, parts, " -> ")
      dest = parts[2]
      sub("^" target "/", "", dest)
      print dest
      next
    }

    /^\[DRY-RUN\] create: / {
      dest = $0
      sub(/^\[DRY-RUN\] create: /, "", dest)
      sub(/ from .*/, "", dest)
      sub("^" target "/", "", dest)
      print dest
    }
  '
}

normalize_generated_adapter_inventory() {
  local tool="$1"
  local path

  while IFS= read -r path; do
    case "$tool" in
      claude-code)
        case "$path" in
          CLAUDE.md) echo "CLAUDE.md" ;;
          .claude/commands/ai-best-practice/*) echo ".claude/commands/ai-best-practice/" ;;
          .claude/skills/*) echo ".claude/skills/" ;;
          .claude/hooks/*) echo ".claude/hooks/" ;;
          .claude/settings.json.example) echo ".claude/settings.json.example" ;;
          .claude/output-styles/concise.md) echo ".claude/output-styles/concise.md" ;;
        esac
        ;;
      cursor)
        case "$path" in
          .cursorrules) echo ".cursorrules" ;;
          .cursor/rules/*.mdc) echo ".cursor/rules/*.mdc" ;;
        esac
        ;;
      codex)
        ;;
    esac
  done | sort -u
}

extract_decision_adapter_inventory() {
  local file="$1"

  awk '
    /^## Adapter Files$/ { in_section = 1; next }
    in_section && /^## / { exit }
    in_section && $0 ~ /`[^`]+`/ {
      line = $0
      sub(/^[^`]*`/, "", line)
      sub(/`.*/, "", line)
      print line
    }
  ' "$file" | sort -u
}

compare_tool_decision_inventory() {
  local tool="$1"
  local file="$2"
  local generated_inventory
  local documented_inventory

  generated_inventory="$(
    extract_emitted_target_paths "$tool" "$(tool_decision_stack "$tool")" \
      | normalize_generated_adapter_inventory "$tool"
  )"
  documented_inventory="$(extract_decision_adapter_inventory "$file")"

  if [[ "$generated_inventory" != "$documented_inventory" ]]; then
    echo "Tool decision record drift detected for $tool: $file"
    diff -u <(printf '%s\n' "$generated_inventory") <(printf '%s\n' "$documented_inventory") || true
    status=1
  fi
}

run_tool_decision_audit() {
  local file
  local tool

  echo "Checking tool decision records against generator output..."

  for file in "${TOOL_DECISION_FILES[@]}"; do
    assert_tool_decision_sections "$file"
    tool="$(basename "$file" .md)"
    compare_tool_decision_inventory "$tool" "$file"
  done
}

self_test() {
  local tmpdir
  local tmpout

  tmpdir="$(mktemp -d)"
  tmpout="$(mktemp)"

  if ! self_test_portable "$tmpdir" "$tmpout"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi

  if ! self_test_learning_audit "$tmpdir" "$tmpout"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi

  if ! self_test_cursor_audit "$tmpdir"; then
    rm -rf "$tmpdir" "$tmpout"
    exit 1
  fi

  if ! self_test_claude_audit "$tmpdir"; then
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
  run_portable_scan "$tmp_output" "${PORTABLE_POLICY_FILES[@]}"
  run_learning_doc_audit "$tmp_output" "${LEARNING_DOC_FILES[@]}"
  run_routing_drift_audit
  run_cursor_adapter_audit
  run_claude_adapter_audit
  run_tool_decision_audit

  rm -f "$tmp_output"

  if [[ $status -eq 0 ]]; then
    echo "Portability and adapter audit passed."
  fi

  exit $status
}

run_adapter_only() {
  status=0
  run_cursor_adapter_audit
  run_claude_adapter_audit

  if [[ $status -eq 0 ]]; then
    echo "Adapter audit passed."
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
