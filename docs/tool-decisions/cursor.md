# Tool Decision: cursor

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

## Tool
`cursor`

## Proposed Loading Tier
Thin adapter shim

## Discovery Model
Cursor can auto-load repo guidance from `.cursorrules` and stack-specific `.cursor/rules/*.mdc` files when those files are emitted into the target repo.

## Adapter Files
- `.cursorrules`
- `.cursor/rules/*.mdc` for supported stacks

## Evaluation Checklist
- How does the tool discover repo instructions?
  - Through `.cursorrules` and stack-specific `.cursor/rules/*.mdc` files in the target repo.
- Can it consume a canonical root file directly?
  - Not as the first-class contract used by this repo today.
- Does it need generated config files?
  - Yes. The shim files are emitted for Cursor targets.
- Does it have command, rules, or hook equivalents?
  - It supports repo-local rules files, which this repo uses as pointer-only shims.
- Can the repo support it without duplicating canonical prose?
  - Yes. The current Cursor assets route back to `AGENTS.md`, `rules/`, and `playbooks/` without carrying standalone rule bodies.

## Decision
Pass. `cursor` remains first-class adapter supported.

## Why This Is Safe
Cursor gets auto-loadable shim files, while the canonical guidance remains in the portable core and the shim audit verifies pointer-only behavior.
