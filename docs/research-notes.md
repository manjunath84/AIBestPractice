# Research Notes

Condensed design notes from the research that informed AIBestPractice.

## Core Findings

### 1. Context is scarce
Root context files should stay short and load-bearing. Details belong in deeper files that are read only when relevant.

### 2. Narrow rules outperform giant rule dumps
Small, single-purpose rule files reduce contradiction and make the rules easier to apply consistently.

### 3. Strong language matters
ALWAYS and NEVER produce clearer behavioral constraints than weak wording such as "prefer" or "try to".

### 4. Verification is the highest leverage guardrail
Every workflow should end with a concrete verification step:
- a test command
- a diff review
- an expected output
- a screenshot when the change is visual

### 5. Spec-first beats jump-to-code
Planning before editing reduces rework, especially when the change crosses multiple files or layers.

### 6. Mistakes compound unless they become rules
The durable advantage comes from converting repeated failures into explicit rules and playbooks.

## Architecture Implications

These findings drove the repository layout:

- `AGENTS.md` is the authored root contract
- `rules/` holds stable domain guidance
- `playbooks/` holds reusable task workflows
- `workflows/` and `checklists/` hold portable operating guidance
- `tool-configs/` isolates adapter-specific assets from the portable core

## Practical Defaults

| Metric | Threshold |
|--------|-----------|
| Root context length | under 100 lines when practical |
| Rule file length | under 200 lines when practical |
| PR size | under 400 lines changed when practical |
| Unit test coverage target | at least 80% |
| Integration test coverage target | at least 60% |
| Repeated failed attempts before restart | 2 |

## Operating Principle

The repo should make the safe path easy:
- read the right rule
- follow the right playbook
- verify the result
- record the lesson if the rules were not enough
