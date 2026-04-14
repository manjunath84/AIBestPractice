# CLAUDE.md

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Claude adapter for this repository.

## Canonical Context
The authored source of truth lives in `AGENTS.md`. Read `@AGENTS.md` first.

## Quick Links
- Rules:
  - `@rules/general.md`
  - `@rules/java.md`
  - `@rules/python.md`
  - `@rules/spring-boot.md`
  - `@rules/fastapi.md`
  - `@rules/security.md`
  - `@rules/testing-unit.md`
  - `@rules/testing-integration.md`
  - `@rules/testing-general.md`
- Core routes:
  - `@playbooks/plan.md`
  - `@playbooks/apply-rules.md`
  - `@playbooks/review.md`
  - `@playbooks/security-check.md`
  - `@playbooks/migration-check.md`
  - `@playbooks/senior-agentic-engineer-review.md`
- Implementation helpers:
  - `@playbooks/tdd-loop.md`
  - `@playbooks/test.md`
  - `@playbooks/dependency-audit.md`

## Adapter Assets
- Claude-only command assets live in `tool-configs/claude-code/commands/`.
- Claude-only skill assets live in `tool-configs/claude-code/skills/`.
- Claude-only hook examples live in `tool-configs/claude-code/hooks/`.

## Maintenance
- Keep this file thin.
- Use `docs/operator-guide.md` for task routing inside this repo.
- Put shared guidance in `AGENTS.md`, `rules/`, or `playbooks/`.
- Put adapter-only behavior in `tool-configs/claude-code/`.
