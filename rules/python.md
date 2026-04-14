# rules/python.md
# Python 3.11+ coding rules. These rules MUST be followed for all Python code in any project.

## Overview
All Python code targets Python 3.11+. Use type hints everywhere, prefer dataclasses and Pydantic
for data shapes, use `pathlib` for file paths, and use `match` statements for structural pattern matching.

---

## Rules

### Type Hints
- ALWAYS annotate every function parameter and return type. Why: catches errors at analysis time, not runtime.
- NEVER use `Any` unless bridging untyped third-party code. Document why with a comment.
- ALWAYS use `X | Y` union syntax (Python 3.10+) instead of `Optional[X]` or `Union[X, Y]`.
- ALWAYS use `list[T]`, `dict[K, V]`, `tuple[T, ...]` (lowercase) instead of `List`, `Dict`, `Tuple` from `typing`.
- ALWAYS run `mypy --strict` (or `pyright`) in CI. NEVER ship code that fails type checking.

### Data Classes and Pydantic
- ALWAYS use `@dataclass` (with `frozen=True` for immutable data) or Pydantic `BaseModel` for structured data — NEVER plain dicts.
- ALWAYS use Pydantic `BaseModel` for data that crosses service/API boundaries (request/response, events).
- ALWAYS use Pydantic `model_validator` and `field_validator` for business rule validation — NEVER validate in service layer what Pydantic can catch at the boundary.
- NEVER use mutable default arguments (`def f(x=[]):`). Use `field(default_factory=list)` in dataclasses.

### File Paths
- ALWAYS use `pathlib.Path` for file system operations. NEVER use `os.path` string manipulation.
- ALWAYS use `/` operator for path joining: `base_dir / "config" / "settings.toml"`.

### Error Handling
- ALWAYS define domain-specific exception classes that inherit from a base project exception.
- NEVER raise bare `Exception`. Raise the most specific exception type available.
- ALWAYS use `raise ... from e` when wrapping exceptions to preserve the chain.
- NEVER use bare `except:` — always specify the exception type(s).

### Pattern Matching
- ALWAYS use `match` statements for dispatching on type, shape, or value (Python 3.10+) instead of `isinstance` chains.
- ALWAYS cover all cases or add an explicit `case _:` fallback with a meaningful action.

### Logging
- ALWAYS use the `logging` module. NEVER use `print()` for diagnostic output.
- ALWAYS use `logging.getLogger(__name__)` at module level — one logger per module.
- ALWAYS use lazy formatting: `log.info("User %s logged in", user_id)`. NEVER use f-strings in log calls.
- NEVER log sensitive data (passwords, tokens, PII) at any level.

### Imports and Modules
- ALWAYS group imports: stdlib → third-party → local, separated by blank lines.
- NEVER use wildcard imports (`from module import *`). They pollute the namespace and hide dependencies.
- ALWAYS use absolute imports for project-internal modules.

### Performance and Safety
- ALWAYS use `with` statements (context managers) for resources (files, DB connections, locks).
- NEVER use `eval()` or `exec()` on user-supplied input. Why: remote code execution risk.
- ALWAYS use `tomllib` (stdlib, Python 3.11+) for TOML config files instead of third-party parsers.

---

## Examples

### Type Hints — WRONG vs RIGHT

```python
# WRONG — no hints, ambiguous return
def get_user(id):
    return db.find(id)

# RIGHT — fully typed
def get_user(user_id: int) -> User | None:
    return db.find(user_id)
```

### Data Shape — WRONG vs RIGHT

```python
# WRONG — untyped dict
def create_order(data: dict) -> dict:
    return {"id": data["product"], "qty": data["qty"]}

# RIGHT — Pydantic models at boundaries
from pydantic import BaseModel, field_validator

class CreateOrderRequest(BaseModel):
    product_id: int
    quantity: int

    @field_validator("quantity")
    @classmethod
    def quantity_must_be_positive(cls, v: int) -> int:
        if v <= 0:
            raise ValueError("quantity must be positive")
        return v

class OrderResponse(BaseModel):
    order_id: int
    product_id: int
    quantity: int
```

### Pattern Matching — WRONG vs RIGHT

```python
# WRONG — isinstance chain
def describe_event(event):
    if isinstance(event, OrderPlaced):
        return f"Placed {event.order_id}"
    elif isinstance(event, OrderCancelled):
        return f"Cancelled: {event.reason}"
    # new event types silently fall through

# RIGHT — match statement with exhaustive coverage
def describe_event(event: OrderEvent) -> str:
    match event:
        case OrderPlaced(order_id=oid):
            return f"Placed {oid}"
        case OrderCancelled(reason=r):
            return f"Cancelled: {r}"
        case OrderShipped(carrier=c):
            return f"Shipped via {c}"
        case _:
            raise ValueError(f"Unknown event type: {type(event)}")
```

### Paths — WRONG vs RIGHT

```python
# WRONG
import os
config_path = os.path.join(os.path.dirname(__file__), "..", "config", "settings.toml")

# RIGHT
from pathlib import Path
config_path = Path(__file__).parent.parent / "config" / "settings.toml"
```

### Exception Chaining — WRONG vs RIGHT

```python
# WRONG — loses original cause
try:
    result = external_client.call()
except requests.HTTPError:
    raise ServiceUnavailableError("Payment failed")

# RIGHT — preserves chain
try:
    result = external_client.call()
except requests.HTTPError as e:
    raise ServiceUnavailableError(f"Payment service error for order {order_id}") from e
```

### Dataclass with Immutability — WRONG vs RIGHT

```python
# WRONG — mutable default, no types
@dataclass
class Config:
    tags = []   # mutable default shared across instances!

# RIGHT — frozen immutable dataclass
from dataclasses import dataclass, field

@dataclass(frozen=True)
class Config:
    tags: tuple[str, ...] = field(default_factory=tuple)
    max_retries: int = 3
    timeout_seconds: float = 30.0
```
