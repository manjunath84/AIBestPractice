# CLAUDE.md

Claude adapter for this repository.

Read `@AGENTS.md` first.
Use `docs/operator-guide.md` for task routing inside this repo.
Pull in the relevant files under `@rules/` and `@playbooks/` for the current task.

## Adapter Assets
- Claude-only command assets live in `tool-configs/claude-code/commands/`.
- Claude-only skill assets live in `tool-configs/claude-code/skills/`.
- Claude-only hook examples live in `tool-configs/claude-code/hooks/`.

## Maintenance
- Keep shared guidance in `AGENTS.md`, `rules/`, or `playbooks/`.
- Keep adapter-only behavior in `tool-configs/claude-code/`.
