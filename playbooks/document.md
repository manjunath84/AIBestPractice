# Documentation Playbook

Use this playbook when documenting a file, feature, API, or architectural decision.

## Relevant References
- `rules/documentation.md`

## Steps
1. Determine the documentation type:
   - API
   - method or function contract
   - architecture decision record
   - README update
2. Read the existing documentation before editing.
3. Document only the contract and behavior that are not obvious from the code.
4. For README updates, verify every command you add.
5. Re-read the result and delete any sentence that adds no information.

## ADR Template
```text
# ADR-NNN: [Title]
## Status: Proposed | Accepted | Superseded
## Context
## Decision
## Consequences
```
