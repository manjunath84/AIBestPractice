# Tool Support Matrix

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

This matrix describes how AIBestPractice delivers project context today.

| Tool | Loading tier | Current repo mechanism | Auto-load on repo open | One-step workaround | First-class adapter supported |
|------|--------------|------------------------|------------------------|---------------------|-------------------------------|
| `claude-code` | Thin adapter shim | `apply.sh --tool claude-code` emits `CLAUDE.md` plus `.claude/` assets that point back to the portable core | Yes, after adapter emission | Not needed | Yes |
| `cursor` | Thin adapter shim | `apply.sh --tool cursor` emits pointer-only `.cursorrules` and stack-specific `.cursor/rules/*.mdc` files that route back to the portable core | Yes, after adapter emission | Not needed | Yes |
| `codex` | Native root discovery | `AGENTS.md` is consumed directly from the project root | Yes | Not needed | Yes |
| `github-copilot` | Bootstrap workaround | No shipped adapter in this repo yet | No repo-managed guarantee today | Use the one-step bootstrap prompt from `docs/universal-context-bootstrap.md` | No |
| `windsurf` | Bootstrap workaround | No shipped adapter in this repo yet | No repo-managed guarantee today | Use the one-step bootstrap prompt from `docs/universal-context-bootstrap.md` | No |
| `antigravity` | Evaluation only | Repo-level instruction contract is not verified | No | Do not claim support until the discovery model is confirmed | No |

## Notes

- “Auto-load on repo open” means the repo itself provides a native or generated path that exposes the minimum context payload.
- “First-class adapter supported” means the tool has a documented repo contract plus `tool-configs/<tool>/` assets or native `AGENTS.md` consumption.
- Tools in workaround or evaluation mode must not be added to `scripts/apply.sh --tool` until their discovery contract is verified.
- Any future first-class support claim also needs a decision record under `docs/tool-decisions/`.
- This file is an inventory. If it conflicts with the RFC, the RFC wins.
