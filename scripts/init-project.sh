#!/usr/bin/env bash
# init-project.sh — Interactive: choose stack and generate context files for a new project.
# Works on macOS and Linux.
#
# Usage:
#   ./scripts/init-project.sh
#   ./scripts/init-project.sh --target /path/to/project --stack java-spring-boot --name MyService

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIBP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
STACK=""
PROJECT_NAME=""

# Parse optional non-interactive arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --stack)  STACK="$2";  shift 2 ;;
    --name)   PROJECT_NAME="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

echo "============================"
echo " AIBestPractice Init Project"
echo "============================"

# Interactive prompts if args not provided
if [[ -z "$PROJECT_NAME" ]]; then
  read -rp "Project name (e.g., payment-service): " PROJECT_NAME
fi

if [[ -z "$TARGET" ]]; then
  read -rp "Target directory [./${PROJECT_NAME}]: " TARGET
  TARGET="${TARGET:-"./${PROJECT_NAME}"}"
fi

if [[ -z "$STACK" ]]; then
  echo ""
  echo "Select stack:"
  echo "  1) java-spring-boot"
  echo "  2) python-fastapi"
  echo "  3) generic"
  read -rp "Choice [1]: " STACK_CHOICE
  case "${STACK_CHOICE:-1}" in
    1) STACK="java-spring-boot" ;;
    2) STACK="python-fastapi" ;;
    3) STACK="generic" ;;
    *) echo "Invalid choice"; exit 1 ;;
  esac
fi

echo ""
echo " Project: $PROJECT_NAME"
echo " Target:  $TARGET"
echo " Stack:   $STACK"
echo ""
read -rp "Proceed? [Y/n]: " CONFIRM
CONFIRM="${CONFIRM:-Y}"
[[ "$CONFIRM" =~ ^[Nn] ]] && echo "Aborted." && exit 0

# Create target directory
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

# Apply rules
"$AIBP_DIR/scripts/apply.sh" --target "$TARGET" --stack "$STACK"

# Replace placeholder project name in generated CLAUDE.md
if [[ -f "$TARGET/CLAUDE.md" ]]; then
  # macOS-compatible sed (no -i without backup extension on BSD sed)
  if [[ "$(uname)" == "Darwin" ]]; then
    sed -i '' "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$TARGET/CLAUDE.md"
    sed -i '' "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$TARGET/AGENTS.md" 2>/dev/null || true
  else
    sed -i "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$TARGET/CLAUDE.md"
    sed -i "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$TARGET/AGENTS.md" 2>/dev/null || true
  fi
  echo "[filled]  Project name '$PROJECT_NAME' inserted into CLAUDE.md"
fi

# Create .gitignore if missing
if [[ ! -f "$TARGET/.gitignore" ]]; then
  cat > "$TARGET/.gitignore" << 'EOF'
# Java
target/
*.class
*.jar
!**/gradle-wrapper.jar
.gradle/

# Python
__pycache__/
*.pyc
*.pyo
.venv/
dist/
*.egg-info/
.pytest_cache/
.mypy_cache/
.ruff_cache/
htmlcov/

# IDE
.idea/
.vscode/
*.iml

# Environment
.env
.env.local
.env.*.local

# Claude Code (personal settings — do not commit)
.claude/settings.local.json

# OS
.DS_Store
Thumbs.db
EOF
  echo "[created] $TARGET/.gitignore"
fi

# Create .env.example if missing
if [[ ! -f "$TARGET/.env.example" ]]; then
  case "$STACK" in
    java-spring-boot)
      cat > "$TARGET/.env.example" << 'EOF'
# Database
DB_URL=jdbc:postgresql://localhost:5432/mydb
DB_USERNAME=postgres
DB_PASSWORD=

# Application
SPRING_PROFILES_ACTIVE=dev
EOF
      ;;
    python-fastapi)
      cat > "$TARGET/.env.example" << 'EOF'
# Database
DATABASE_URL=postgresql+asyncpg://postgres:password@localhost:5432/mydb

# Security
SECRET_KEY=

# Application
DEBUG=false
EOF
      ;;
    *)
      echo "# Add required environment variables here" > "$TARGET/.env.example"
      ;;
  esac
  echo "[created] $TARGET/.env.example"
fi

echo ""
echo "============================"
echo " Project initialized: $PROJECT_NAME"
echo "============================"
echo ""
echo " Next steps:"
echo "  1. cd $TARGET"
echo "  2. Fill in the WHAT/WHY/HOW sections in CLAUDE.md"
echo "  3. Copy .env.example to .env and fill in values"
echo "  4. Initialize your project (Spring Initializr, uv init, etc.)"
echo "  5. Write your first failing test before any implementation (TDD)"
echo "  6. See workflows/new-project-setup.md for the full checklist"
