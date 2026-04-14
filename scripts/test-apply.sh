#!/usr/bin/env bash
# test-apply.sh — smoke tests for apply.sh behavior.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

echo "Test 1: idempotent apply on the same target"
mkdir -p "$tmpdir/idempotent"
"$REPO_DIR/scripts/apply.sh" --target "$tmpdir/idempotent" --stack java-spring-boot --tool claude-code >/dev/null
"$REPO_DIR/scripts/apply.sh" --target "$tmpdir/idempotent" --stack java-spring-boot --tool claude-code >/dev/null
"$REPO_DIR/scripts/sync.sh" --target "$tmpdir/idempotent" >/dev/null

echo "Test 2: retrofit conflict preserves existing file"
mkdir -p "$tmpdir/conflict/playbooks"
printf '%s\n' 'custom local plan' > "$tmpdir/conflict/playbooks/plan.md"
if "$REPO_DIR/scripts/apply.sh" --target "$tmpdir/conflict" --stack generic --tool claude-code >/dev/null 2>&1; then
  echo "Expected retrofit conflict to fail"
  exit 1
fi
if ! grep -q 'custom local plan' "$tmpdir/conflict/playbooks/plan.md"; then
  echo "Existing playbook was overwritten"
  exit 1
fi

echo "Test 3: cursor stack rules are emitted"
mkdir -p "$tmpdir/cursor"
"$REPO_DIR/scripts/apply.sh" --target "$tmpdir/cursor" --stack java-spring-boot --tool cursor >/dev/null
[[ -f "$tmpdir/cursor/.cursorrules" ]]
[[ -f "$tmpdir/cursor/.cursor/rules/java.mdc" ]]
[[ -f "$tmpdir/cursor/.cursor/rules/spring.mdc" ]]
"$REPO_DIR/scripts/sync.sh" --target "$tmpdir/cursor" >/dev/null

echo "Test 4: codex uses AGENTS.md without extra adapter files"
mkdir -p "$tmpdir/codex"
"$REPO_DIR/scripts/apply.sh" --target "$tmpdir/codex" --stack generic --tool codex >/dev/null
[[ -f "$tmpdir/codex/AGENTS.md" ]]
[[ ! -d "$tmpdir/codex/.codex" ]]

echo "Test 5: default tool selection stays narrow"
mkdir -p "$tmpdir/default-tool"
"$REPO_DIR/scripts/apply.sh" --target "$tmpdir/default-tool" --stack generic >/dev/null
[[ -f "$tmpdir/default-tool/CLAUDE.md" ]]
[[ ! -f "$tmpdir/default-tool/.cursorrules" ]]

echo "Apply script tests passed."
