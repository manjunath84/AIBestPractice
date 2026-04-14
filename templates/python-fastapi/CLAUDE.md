# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## WHAT — What this project is

**[PROJECT_NAME]** is a [brief description] built with FastAPI.

**Stack:**
- Python 3.11+
- FastAPI 0.x with Pydantic v2
- PostgreSQL 16 with SQLAlchemy 2.0 (async) + Alembic
- pytest + testcontainers-python
- uv (or pip — update this)

**Structure:**
```
src/[package]/
├── api/
│   └── v1/
│       ├── routers/       # FastAPI APIRouter — HTTP mapping only
│       └── dependencies/  # Depends() functions
├── services/              # Business logic
├── repositories/          # Database access
├── models/
│   ├── domain/            # SQLAlchemy ORM models
│   └── schemas/           # Pydantic request/response models
└── core/
    ├── config.py          # pydantic-settings BaseSettings
    └── database.py        # Async session factory

tests/
├── unit/                  # Fast, no DB
└── integration/           # Testcontainers PostgreSQL
```

---

## WHY — Why this project exists

[One paragraph explaining the business problem this solves.]

---

## HOW — How to work on this project

### Build and run
```bash
uv sync
uv run uvicorn src.[package].main:app --reload
# App starts at http://localhost:8000
# Swagger UI: http://localhost:8000/docs
```

### Run tests
```bash
uv run pytest                    # all tests
uv run pytest tests/unit/        # unit tests only (fast)
uv run pytest tests/integration/ # integration tests (requires Docker)
uv run pytest tests/unit/test_user_service.py::test_create_user  # single test
```

### Required environment variables
```
DATABASE_URL=postgresql+asyncpg://user:pass@localhost:5432/[dbname]
SECRET_KEY=
```
Copy `.env.example` to `.env` and fill in values.

---

## Rules — ALWAYS read before editing

| Domain | Rule file |
|--------|-----------|
| General | @rules/general.md |
| Python 3.11+ | @rules/python.md |
| FastAPI | @rules/fastapi.md |
| Security | @rules/security.md |
| Unit tests | @rules/testing-unit.md |
| Integration tests | @rules/testing-integration.md |
| Database | @rules/database.md |
| API design | @rules/api-design.md |
| Git | @rules/git.md |

## Critical constraints
- ALWAYS type-hint every function parameter and return value.
- ALWAYS define separate Pydantic models for request, response, and ORM — NEVER reuse them.
- NEVER use SQLite as a stand-in for PostgreSQL in integration tests — use testcontainers-python.
- NEVER use `Any` type without a documented reason.
- ALWAYS use `pathlib.Path` for file paths — NEVER `os.path`.
