# Cursor Adapter Assets

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Cursor uses the same portable core as every other tool:
- `AGENTS.md`
- `rules/`
- `playbooks/`
- `workflows/`
- `checklists/`

This directory holds Cursor-only adapter files:
- `.cursorrules.example`
- stack-specific `.cursor/rules/*.mdc` files under `templates/<stack>/`

These files are pointer-only adapter assets. Shared guidance still belongs in `AGENTS.md`, `rules/`, `playbooks/`, `workflows/`, and `checklists/`.
Use `docs/operator-guide.md` for repo task routing; this directory is not a second policy source.
