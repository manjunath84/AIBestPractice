# Claude Adapter Assets

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

This directory contains Claude-only assets that sit on top of the portable core:

- `templates/` — thin `CLAUDE.md` adapters that point back to `AGENTS.md`
- `commands/` — slash-command adapters
- `skills/` — skill metadata adapters
- `hooks/` — optional hook examples
- `settings.json.example` — example adapter configuration

Shared guidance belongs in `AGENTS.md`, `rules/`, and `playbooks/`, not here.
Command and skill files in this directory keep Claude-specific metadata only. The procedure text lives in `playbooks/`.
Use `docs/operator-guide.md` when you need task routing across the canonical, reference, and learning layers.
