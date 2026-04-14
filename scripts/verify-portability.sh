#!/usr/bin/env bash
# verify-portability.sh — fail if canonical docs drift back into adapter-specific syntax.

set -euo pipefail
shopt -s nullglob

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$REPO_DIR"

FILES=(
  "AGENTS.md"
  "README.md"
  docs/*.md
  docs/rfcs/*.md
  workflows/*.md
  checklists/*.md
  playbooks/*.md
  "templates/AGENTS.md.template"
  "templates/generic/AGENTS.md"
  "templates/java-spring-boot/AGENTS.md"
  "templates/python-fastapi/AGENTS.md"
)

PATTERNS=(
  "@rules"
  "Claude Code"
  "/compact"
  "/clear"
  "Shift+Tab"
  "allowed-tools"
  "user-invocable"
  ".claude/skills"
  "ANTHROPIC_MODEL"
)

status=0

echo "Checking canonical files for adapter-specific syntax..."

for pattern in "${PATTERNS[@]}"; do
  if rg -n -F "$pattern" "${FILES[@]}" >/tmp/aibp-portability-check.out 2>/dev/null; then
    echo "Forbidden pattern found: $pattern"
    cat /tmp/aibp-portability-check.out
    status=1
  fi
done

rm -f /tmp/aibp-portability-check.out

if [[ $status -eq 0 ]]; then
  echo "Portability check passed."
fi

exit $status
