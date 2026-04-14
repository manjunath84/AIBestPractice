# Tool Decision: claude-code

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

## Tool
`claude-code`

## Proposed Loading Tier
Thin adapter shim

## Discovery Model
Claude Code reads a root `CLAUDE.md` file and can also consume `.claude/` command, skill, and hook assets when they are emitted into the target repo.

`scripts/apply.sh` defaults to `--tool claude-code`, so this adapter path is also the repo's default generated tool output.

## Adapter Files
- `CLAUDE.md`
- `.claude/commands/ai-best-practice/`
- `.claude/skills/`
- `.claude/hooks/`
- `.claude/settings.json.example`
- `.claude/output-styles/concise.md`

## Evaluation Checklist
- How does the tool discover repo instructions?
  - Through `CLAUDE.md` at the repo root plus optional `.claude/` assets.
- Can it consume a canonical root file directly?
  - Not reliably enough for first-class support; it expects its own root adapter file.
- Does it need generated config files?
  - Yes. The root adapter file and optional `.claude/` assets are emitted.
- Does it have command, rules, or hook equivalents?
  - Yes. Claude Code can use command assets, skill metadata, and hook examples.
- Can the repo support it without duplicating canonical prose?
  - Yes. The adapter files stay thin and point back to `AGENTS.md`, `rules/`, and `playbooks/`.

## Decision
Pass. `claude-code` remains first-class adapter supported.

## Why This Is Safe
Claude Code gets the startup behavior it needs while the authored project contract stays in the portable core.
