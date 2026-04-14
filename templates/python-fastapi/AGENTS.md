# AGENTS.md

Portable root context file for this FastAPI project.

## Project Overview

**[PROJECT_NAME]**: [Brief description of what this system does.]

**Stack:**
- Python 3.11+
- FastAPI
- PostgreSQL 16
- SQLAlchemy 2.x
- Alembic
- pytest and Testcontainers

## Architecture

```text
src/[package]/
├── api/
│   └── v1/
│       ├── routers/       # HTTP mapping only
│       └── dependencies/  # Dependency wiring
├── services/              # Business logic
├── repositories/          # Data access
├── models/
│   ├── domain/            # SQLAlchemy models
│   └── schemas/           # Pydantic request/response models
└── core/
    ├── config.py          # Settings and env parsing
    └── database.py        # Session factory
```

## Build and Test Commands

```bash
# Install dependencies
uv sync

# Run locally
uv run uvicorn src.[package].main:app --reload

# Run all tests
uv run pytest

# Run unit tests only
uv run pytest tests/unit/
```

## Rules Quick-Reference

| Domain | File |
|--------|------|
| General | `rules/general.md` |
| Python 3.11+ | `rules/python.md` |
| FastAPI | `rules/fastapi.md` |
| Security | `rules/security.md` |
| Unit tests | `rules/testing-unit.md` |
| Integration tests | `rules/testing-integration.md` |
| Database | `rules/database.md` |
| API design | `rules/api-design.md` |
| Git | `rules/git.md` |

## Core Routes
- `playbooks/plan.md`
- `playbooks/apply-rules.md`
- `playbooks/review.md`
- `playbooks/migration-check.md`
- `playbooks/security-check.md`
- `playbooks/senior-agentic-engineer-review.md`

## Implementation Helpers
- `playbooks/tdd-loop.md`
- `playbooks/test.md`
- `playbooks/dependency-audit.md`

## Reference-Only Playbooks
- `playbooks/refactor.md`
- `playbooks/document.md`

## Critical Constraints
- ALWAYS type-annotate parameters and return values.
- ALWAYS use Pydantic models at API boundaries.
- NEVER use SQLite as a stand-in for PostgreSQL in integration tests.
- NEVER use `Any` for user-controlled inputs without a documented reason.
- ALWAYS use `pathlib.Path` for filesystem work.

## Project-Specific Conventions

[Add anything specific to this service that overrides or extends the shared rules.]
