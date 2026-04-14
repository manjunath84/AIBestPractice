# CLAUDE.md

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
- Playbooks:
  - `@playbooks/plan.md`
  - `@playbooks/tdd-loop.md`
  - `@playbooks/review.md`
  - `@playbooks/security-check.md`

## Adapter Assets
- Claude-only command assets live in `tool-configs/claude-code/commands/`.
- Claude-only skill assets live in `tool-configs/claude-code/skills/`.
- Claude-only hook examples live in `tool-configs/claude-code/hooks/`.

## Maintenance
- Keep this file thin.
- Put shared guidance in `AGENTS.md`, `rules/`, or `playbooks/`.
- Put adapter-only behavior in `tool-configs/claude-code/`.
