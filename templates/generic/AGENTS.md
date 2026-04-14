# AGENTS.md

Portable root context file for this project.

## Project Overview

**[PROJECT_NAME]**: [Brief description.]

**Stack:** [Languages, frameworks, databases]

## Core Principles (ALWAYS enforce)

1. ALWAYS read the relevant rule file from `rules/` before editing a domain.
2. ALWAYS search for existing implementations before writing new code.
3. ALWAYS run tests after every change and fix failures before committing.
4. ALWAYS validate at service/API boundaries.
5. NEVER hardcode environment-specific values (URLs, ports, secrets).
6. ALWAYS define a verification path that an agent or human can run without guesswork.

## Architecture

```text
[INSERT LAYER DIAGRAM]
```

## Build and Test

```bash
# Build
[INSERT]

# Run locally
[INSERT]

# Run all tests
[INSERT]

# Run focused tests
[INSERT]
```

## Rules Quick-Reference

| Domain | File |
|--------|------|
| General | `rules/general.md` |
| Security | `rules/security.md` |
| Testing | `rules/testing-general.md` |
| API design | `rules/api-design.md` |
| Git | `rules/git.md` |

## Core Routes
- `playbooks/plan.md`
- `playbooks/apply-rules.md`
- `playbooks/review.md`
- `playbooks/security-check.md`
- `playbooks/migration-check.md`

## Implementation Helpers
- `playbooks/senior-agentic-engineer-review.md`
- `playbooks/tdd-loop.md`
- `playbooks/test.md`
- `playbooks/dependency-audit.md`

## Reference-Only Playbooks
- `playbooks/refactor.md`
- `playbooks/document.md`
