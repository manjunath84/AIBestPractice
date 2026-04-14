# AGENTS.md

## Project Overview

**[PROJECT_NAME]**: [Brief description.]

**Stack:** [Languages, frameworks, databases]

## Core Principles (ALWAYS enforce)

1. ALWAYS read the relevant rule file from `rules/` before editing a domain.
2. ALWAYS search for existing implementations before writing new code.
3. ALWAYS run tests after every change and fix failures before committing.
4. ALWAYS validate at service/API boundaries.
5. NEVER hardcode environment-specific values (URLs, ports, secrets).

## Architecture

```
[INSERT LAYER DIAGRAM]
```

## Build and Test

```bash
[INSERT COMMANDS]
```

## Rules Quick-Reference

| Domain | File |
|--------|------|
| General | rules/general.md |
| Security | rules/security.md |
| Testing | rules/testing-general.md |
| API design | rules/api-design.md |
| Git | rules/git.md |
