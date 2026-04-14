# Tool Decision Record Template

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Use this template before claiming first-class support for a new tool.

## Required Sections

1. Tool
2. Proposed loading tier
3. Discovery model
4. Adapter files emitted or not emitted
5. Evaluation checklist answers
6. Decision
7. Why this is safe

## Skeleton

```md
# Tool Decision: <tool>

## Tool
<tool name>

## Proposed Loading Tier
<native root discovery | thin adapter shim | bootstrap workaround | evaluation only>

## Discovery Model
<how the tool discovers repo instructions>

## Adapter Files
<what gets emitted, or why nothing is emitted>

## Evaluation Checklist
- How does the tool discover repo instructions?
- Can it consume a canonical root file directly?
- Does it need generated config files?
- Does it have command, rules, or hook equivalents?
- Can the repo support it without duplicating canonical prose?

## Decision
<pass/fail and current support level>

## Why This Is Safe
<short justification>
```
