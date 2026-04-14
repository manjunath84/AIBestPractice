# rules/fastapi.md
# FastAPI rules. Apply in addition to rules/python.md for all FastAPI projects.

## Overview
These rules govern FastAPI-specific patterns: Pydantic models, dependency injection,
async patterns, routing, and error handling. Read rules/python.md first.

---

## Rules

### Pydantic Models
- ALWAYS define separate Pydantic models for request input, response output, and database schema. NEVER reuse the same model for all three. Why: they have different fields (e.g., response includes `id`, DB model includes timestamps, request excludes both).
- ALWAYS use `model_config = ConfigDict(from_attributes=True)` on response models to enable ORM-to-Pydantic conversion.
- ALWAYS use `Annotated` with `Field(...)` for validation metadata. NEVER put validation logic only in service layer when Pydantic can catch it at the boundary.
- ALWAYS use `BaseModel` for API models. Use `@dataclass(frozen=True)` only for internal value objects that never leave the service layer.

### Routing and Endpoints
- ALWAYS declare response model on every endpoint: `@router.get("/users/{id}", response_model=UserResponse)`.
- ALWAYS group related endpoints in an `APIRouter` with a prefix and tags. NEVER define all routes directly on `app`.
- ALWAYS use `status_code` parameter: `@router.post("/users", status_code=201)`.
- NEVER put business logic in route handler functions. Route handlers call service functions, nothing more.
- ALWAYS use `Annotated[int, Path(...)]` for path parameters and `Annotated[str, Query(...)]` for query parameters.

### Dependency Injection
- ALWAYS use FastAPI's `Depends()` for shared dependencies: database sessions, authentication, pagination parameters.
- ALWAYS define a database session dependency that closes the session in a `finally` block or uses a context manager.
- NEVER instantiate service objects directly inside route handlers — inject them via `Depends()`.
- ALWAYS use `Annotated[T, Depends(f)]` syntax (FastAPI 0.95+) for cleaner dependency declarations.

### Async Patterns
- ALWAYS use `async def` for route handlers that call async I/O (database, HTTP, Redis).
- NEVER mix blocking I/O in async route handlers. Use `asyncio.to_thread()` if a dependency is synchronous.
- NEVER use `time.sleep()` in async code — use `await asyncio.sleep()`.
- ALWAYS use an async database driver (`asyncpg`, `aiosqlite`, SQLAlchemy async) if your routes are `async def`.

### Error Handling
- ALWAYS raise `HTTPException` with a specific `status_code` and `detail` for expected errors.
- ALWAYS add a global exception handler for unexpected errors to return a consistent error body.
- NEVER return `None` from an endpoint with a non-nullable response model — raise `404` instead.
- ALWAYS use `RequestValidationError` handler to return field-level validation errors as `422`.

### Settings
- ALWAYS use `pydantic_settings.BaseSettings` for application configuration.
- ALWAYS instantiate settings as a singleton using `@lru_cache`.
- NEVER access `os.environ` directly in route or service code — use injected settings.

---

## Examples

### Separate Models — WRONG vs RIGHT

```python
# WRONG — one model used for everything
class User(BaseModel):
    id: int | None = None
    name: str
    email: str
    password_hash: str | None = None  # accidentally exposed in response!
    created_at: datetime | None = None

@router.get("/users/{id}", response_model=User)
async def get_user(id: int) -> User: ...

# RIGHT — separate models per layer
class UserCreate(BaseModel):
    name: str
    email: EmailStr
    password: str  # only in request

class UserResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    name: str
    email: str
    # no password, no internal fields

class UserDB(Base):  # SQLAlchemy model — not a Pydantic model
    __tablename__ = "users"
    id: Mapped[int] = mapped_column(primary_key=True)
    ...
```

### Dependency Injection — WRONG vs RIGHT

```python
# WRONG — direct instantiation inside handler
@router.post("/orders")
async def create_order(body: CreateOrderRequest):
    db = SessionLocal()  # not closed on error
    service = OrderService(db)
    return await service.create(body)

# RIGHT — injected session with cleanup
from functools import lru_cache
from typing import Annotated
from fastapi import Depends
from sqlalchemy.ext.asyncio import AsyncSession

async def get_db() -> AsyncGenerator[AsyncSession, None]:
    async with AsyncSessionLocal() as session:
        yield session

DBSession = Annotated[AsyncSession, Depends(get_db)]

@router.post("/orders", status_code=201, response_model=OrderResponse)
async def create_order(body: CreateOrderRequest, db: DBSession):
    return await OrderService(db).create(body)
```

### Error Handling — WRONG vs RIGHT

```python
# WRONG — returns None implicitly, no HTTP status
@router.get("/users/{user_id}", response_model=UserResponse)
async def get_user(user_id: int, db: DBSession):
    user = await user_repo.find(db, user_id)
    return user  # None if not found → 200 with null body

# RIGHT — explicit 404
from fastapi import HTTPException

@router.get("/users/{user_id}", response_model=UserResponse)
async def get_user(user_id: int, db: DBSession):
    user = await user_repo.find(db, user_id)
    if user is None:
        raise HTTPException(status_code=404, detail=f"User {user_id} not found")
    return user
```

### Settings — WRONG vs RIGHT

```python
# WRONG — direct os.environ access scattered everywhere
import os
DATABASE_URL = os.environ.get("DATABASE_URL", "sqlite:///./dev.db")

# RIGHT — pydantic-settings with lru_cache
from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")
    database_url: str
    secret_key: str
    debug: bool = False

@lru_cache
def get_settings() -> Settings:
    return Settings()

AppSettings = Annotated[Settings, Depends(get_settings)]
```
