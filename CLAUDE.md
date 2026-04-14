# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Repository Is
AIBestPractice is a modular, living source of truth for AI-assisted coding rules, templates, and workflows.  
Apply it to any project via `scripts/apply.sh` or manual symlinks.

## Architecture
- `rules/` — One rule file per concern (SRP). Read the relevant file before editing that domain.
- `templates/` — Fill-in-the-blanks CLAUDE.md starters for each stack.
- `commands/` — Slash commands; copy to `.claude/commands/` in target projects.
- `skills/` — Claude Code skills; copy to `.claude/skills/` in target projects.
- `hooks/` — Deterministic guardrails; merge into `.claude/settings.json`.
- `workflows/` — End-to-end workflow guides (new project, retrofit, feature, bug-fix).
- `lessons/` — Living log: every AI mistake → a rule. Update `lessons/lessons.md` after every incident.
- `checklists/` — Quick-reference before commit / PR / deploy / AI code acceptance.
- `scripts/` — `apply.sh`, `sync.sh`, `init-project.sh`.
- `tool-configs/` — Example configs for Claude Code, Cursor, Codex.

## How to Apply to a Project
```bash
# New project
./scripts/apply.sh --target /path/to/project --stack java-spring-boot

# Existing project
# See workflows/retrofit-existing-project.md
```

## Rules Quick-Reference
ALWAYS read the relevant rule file before editing that domain:

| Domain | Rule file |
|--------|-----------|
| General code quality | @rules/general.md |
| Java 21+ | @rules/java.md |
| Python 3.11+ | @rules/python.md |
| Spring Boot | @rules/spring-boot.md |
| FastAPI | @rules/fastapi.md |
| Security | @rules/security.md |
| Unit tests | @rules/testing-unit.md |
| Integration tests | @rules/testing-integration.md |
| Testing (shared) | @rules/testing-general.md |
| API design | @rules/api-design.md |
| Database | @rules/database.md |
| Git / commits | @rules/git.md |
| Code review | @rules/code-review.md |
| Documentation | @rules/documentation.md |
| Performance | @rules/performance.md |

## Updating This Repository
When AI makes a mistake in any project, record it in `lessons/lessons.md` (mistake → rule → file).  
Keep every rule file under 200 lines. Keep this file under 100 lines.
