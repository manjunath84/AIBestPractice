# AGENTS.md

Universal equivalent of CLAUDE.md for Cursor, Codex, Gemini, and other AI coding agents.

## What This Repository Is
AIBestPractice is a modular, living source of truth for AI-assisted coding rules, templates, and workflows.  
Apply it to any project via `scripts/apply.sh` or manual symlinks/copy.

## Architecture
- `rules/` — One rule file per concern (SRP). Read the relevant file before editing that domain.
- `templates/` — Fill-in-the-blanks starters for each stack (java-spring-boot, python-fastapi, generic).
- `commands/` — Reusable slash commands for Claude Code and Cursor.
- `skills/` — Reusable skill definitions for Claude Code.
- `hooks/` — Deterministic guardrails (pre-commit lint, post-edit format, destructive-command block).
- `workflows/` — End-to-end workflow guides.
- `lessons/` — Self-improving knowledge base: mistakes become rules.
- `checklists/` — Pre-commit, pre-PR, pre-deploy, AI-code-acceptance checklists.
- `scripts/` — Automation scripts: apply, sync, init-project.
- `tool-configs/` — Example configs for Claude Code, Cursor, Codex.

## How to Apply to a Project
```bash
# Symlink rules into an existing project
./scripts/apply.sh --target /path/to/project --stack python-fastapi

# Interactive setup for a new project
./scripts/init-project.sh
```

## Core Principles
1. **Progressive disclosure** — Root context files ≤ 100 lines. Details live in `rules/` files.
2. **SRP for rules** — One concern per file. Unit and integration test rules are intentionally separate.
3. **Strong language** — Use ALWAYS/NEVER/IMPORTANT. Never use "prefer", "try to", or "maybe".
4. **Living system** — Every AI mistake becomes a rule in `lessons/lessons.md`.
5. **Verify your work** — Always provide tests, screenshots, or expected outputs so AI can self-check.

## Rules Quick-Reference
ALWAYS read the relevant rule file before editing that domain:

| Domain | Rule file |
|--------|-----------|
| General code quality | rules/general.md |
| Java 21+ | rules/java.md |
| Python 3.11+ | rules/python.md |
| Spring Boot | rules/spring-boot.md |
| FastAPI | rules/fastapi.md |
| Security | rules/security.md |
| Unit tests | rules/testing-unit.md |
| Integration tests | rules/testing-integration.md |
| API design | rules/api-design.md |
| Database | rules/database.md |
| Git / commits | rules/git.md |
| Performance | rules/performance.md |
