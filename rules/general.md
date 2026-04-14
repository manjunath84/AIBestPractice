# rules/general.md
# Universal code-quality rules that apply to every project, regardless of language or framework.

## Overview
These rules govern naming, structure, error handling, and AI workflow discipline.  
They apply when no more-specific rule file exists for the domain you are editing.

---

## Rules

### Naming
- ALWAYS use intention-revealing names. The name must answer: what does this do and why does it exist?
- NEVER use single-letter variables except loop counters (`i`, `j`) and well-established math (`x`, `y`).
- ALWAYS name booleans as questions: `isValid`, `hasPermission`, `canRetry` — not `valid`, `permission`, `retry`.
- NEVER abbreviate unless the abbreviation is universal in the domain (`id`, `url`, `http`, `dto`).

### Functions and Methods
- ALWAYS keep functions under 30 lines. Extract to a named helper when a function grows beyond that.
- ALWAYS give a function one job. If its name contains "and" or "or", split it.
- NEVER write functions with more than 3 parameters without introducing a parameter object/record/dataclass.
- ALWAYS fail fast: validate inputs at the top of the function, return/throw early on invalid state.

### Comments
- NEVER write comments that describe *what* the code does — the code says that already.
- ALWAYS write comments that explain *why* a non-obvious decision was made.
- NEVER leave commented-out code in commits. Delete it; git history preserves it.

### Error Handling
- ALWAYS handle errors at the boundary where you can take meaningful action.
- NEVER swallow exceptions silently (empty catch blocks are forbidden).
- ALWAYS include context in error messages: what was attempted, what failed, relevant IDs.
- NEVER use exceptions for normal control flow (e.g., using exceptions to signal "not found").

### Structure
- ALWAYS search the existing codebase for a utility or pattern before creating a new one. Duplication is the #1 AI anti-pattern.
- NEVER mix concerns in one file: persistence, business logic, and HTTP handling belong in separate layers.
- ALWAYS keep files under 300 lines. Split when a file grows beyond that.
- NEVER generate code that works by accident. Understand the code before committing it.

### Configuration
- ALWAYS read environment-specific values (URLs, ports, timeouts, secrets) from configuration/environment variables — never hardcode them.
- NEVER hardcode `localhost`, `127.0.0.1`, or any environment-specific string in source code.
- ALWAYS provide sensible defaults for optional config values; NEVER silently ignore missing required ones.

### AI Workflow Discipline
- ALWAYS read the relevant rule file for the domain you are about to edit.
- ALWAYS search for existing implementations before writing new code.
- ALWAYS run the test suite after changes and fix every failure before committing.
- NEVER accept AI-generated code without reading and understanding it.
- ALWAYS provide a verification step (test, command, screenshot) so AI can check its own work.

---

## Examples

### Naming — WRONG vs RIGHT

```java
// WRONG
boolean f(String s) { return s.length() > 0; }

// RIGHT
boolean isNonEmpty(String value) { return !value.isBlank(); }
```

```python
# WRONG
def proc(d, f):
    ...

# RIGHT
def process_payment(data: PaymentRequest, fee_calculator: FeeCalculator) -> PaymentResult:
    ...
```

### Early Return — WRONG vs RIGHT

```java
// WRONG
void process(Order order) {
    if (order != null) {
        if (order.isValid()) {
            if (order.hasItems()) {
                // actual logic buried here
            }
        }
    }
}

// RIGHT
void process(Order order) {
    if (order == null) throw new IllegalArgumentException("order must not be null");
    if (!order.isValid()) throw new IllegalStateException("order %s is invalid".formatted(order.id()));
    if (!order.hasItems()) return;
    // actual logic at top level
}
```

### Error Handling — WRONG vs RIGHT

```python
# WRONG
try:
    result = external_api.call()
except Exception:
    pass  # swallowed

# RIGHT
try:
    result = external_api.call()
except ExternalApiError as e:
    logger.error("External API call failed for user_id=%s: %s", user_id, e)
    raise ServiceUnavailableError(f"Payment service unavailable: {e}") from e
```

### Configuration — WRONG vs RIGHT

```java
// WRONG
String url = "http://localhost:8080/api/v1";

// RIGHT
@Value("${payment.service.url}")
private String paymentServiceUrl;
```
