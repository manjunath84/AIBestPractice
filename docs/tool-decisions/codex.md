# Tool Decision: codex

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

## Tool
`codex`

## Proposed Loading Tier
Native root discovery

## Discovery Model
Codex consumes `AGENTS.md` directly from the project root and does not require emitted tool-specific files for the current repo contract.

## Adapter Files
No emitted Codex-only files are required for first-class support today.

## Evaluation Checklist
- How does the tool discover repo instructions?
  - It reads `AGENTS.md` directly from the project root.
- Can it consume a canonical root file directly?
  - Yes.
- Does it need generated config files?
  - No.
- Does it have command, rules, or hook equivalents?
  - Not required for first-class support in this repo because the native root contract is sufficient.
- Can the repo support it without duplicating canonical prose?
  - Yes. Codex uses the portable core directly.

## Decision
Pass. `codex` remains first-class adapter supported through native root discovery.

## Why This Is Safe
Codex works directly from the canonical root contract, so no extra adapter layer is needed to preserve a consistent project context.
