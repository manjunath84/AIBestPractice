#!/usr/bin/env bash
# init-project.sh — Interactive project bootstrapper for AIBestPractice.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AIBP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET=""
STACK=""
TOOL="claude-code"
PROJECT_NAME=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --stack) STACK="$2"; shift 2 ;;
    --tool) TOOL="$2"; shift 2 ;;
    --name) PROJECT_NAME="$2"; shift 2 ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

echo "============================"
echo " AIBestPractice Init Project"
echo "============================"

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
echo " Tool(s): $TOOL"
echo ""
read -rp "Proceed? [Y/n]: " CONFIRM
CONFIRM="${CONFIRM:-Y}"
[[ "$CONFIRM" =~ ^[Nn] ]] && echo "Aborted." && exit 0

mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

"$AIBP_DIR/scripts/apply.sh" --target "$TARGET" --stack "$STACK" --tool "$TOOL"

replace_placeholder() {
  local file="$1"
  [[ -f "$file" ]] || return 0

  if [[ "$(uname)" == "Darwin" ]]; then
    sed -i '' "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$file"
  else
    sed -i "s/\[PROJECT_NAME\]/$PROJECT_NAME/g" "$file"
  fi
}

replace_placeholder "$TARGET/AGENTS.md"
replace_placeholder "$TARGET/CLAUDE.md"
echo "[filled]  Project name '$PROJECT_NAME' inserted into generated context files"

if [[ ! -f "$TARGET/.gitignore" ]]; then
  cat > "$TARGET/.gitignore" <<'EOF'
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

# Assistant-local settings
.claude/settings.local.json

# OS
.DS_Store
Thumbs.db
EOF
  echo "[created] $TARGET/.gitignore"
fi

if [[ ! -f "$TARGET/.env.example" ]]; then
  case "$STACK" in
    java-spring-boot)
      cat > "$TARGET/.env.example" <<'EOF'
# Database
DB_URL=jdbc:postgresql://localhost:5432/mydb
DB_USERNAME=postgres
DB_PASSWORD=

# Application
SPRING_PROFILES_ACTIVE=dev
EOF
      ;;
    python-fastapi)
      cat > "$TARGET/.env.example" <<'EOF'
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
echo "  2. Fill in AGENTS.md with project-specific details"
echo "  3. Replace any remaining placeholders in AGENTS.md and adapter files"
echo "  4. Review any emitted adapter files for the tools you selected"
echo "  5. Copy .env.example to .env and fill in values"
echo "  6. Start with playbooks/plan.md before writing implementation code"
