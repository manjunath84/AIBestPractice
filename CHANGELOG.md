# CHANGELOG

All notable changes to AIBestPractice are documented here.

## [1.0.0] — 2026-04-13

### Added
- Initial repository structure with full modular rule set
- `rules/` — 15 rule files covering general, Java 21+, Python 3.11+, Spring Boot, FastAPI, API design, database, security, unit testing, integration testing, testing-general, git, code-review, documentation, performance
- `templates/` — Starters for java-spring-boot, python-fastapi, and generic stacks
- `commands/` — 7 slash commands: plan, review, test, refactor, security-check, document, apply-rules
- `skills/` — 3 skills: tdd-loop, migration-check, dependency-audit
- `hooks/` — 3 hook configs: post-edit-format, pre-commit-lint, block-destructive
- `workflows/` — 5 workflow guides: new-project-setup, retrofit-existing-project, feature-development, bug-fixing, context-management
- `lessons/lessons.md` — 10 seed entries from common AI coding mistakes
- `lessons/anti-patterns.md` — Common AI anti-patterns with prevention rules
- `checklists/` — 4 checklists: pre-commit, pre-pr, pre-deploy, ai-code-acceptance
- `tool-configs/` — Example configs for Claude Code, Cursor, Codex
- `scripts/apply.sh` — Symlink/copy rules into target projects (macOS + Linux)
- `scripts/sync.sh` — Pull latest rules into all linked projects
- `scripts/init-project.sh` — Interactive project initializer
- `docs/research-notes.md` — Condensed learnings from source research

### Philosophy
- Progressive disclosure: root CLAUDE.md < 100 lines
- SRP for rules: unit and integration test rules intentionally separate (contradictory mocking stances)
- Strong language: ALWAYS/NEVER throughout, never "prefer" or "try to"
- Living system: every AI mistake becomes a permanent rule
