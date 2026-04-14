---
name: review
description: Comprehensive code review checklist. Run on any diff before committing or approving a PR.
allowed-tools: Read, Glob, Grep, Bash
---

# /review — Code Review Checklist

Run this checklist on the current diff or the files specified in $ARGUMENTS.

## Steps

1. **Get the diff.** Run `git diff HEAD` (uncommitted) or `git diff main...HEAD` (branch).

2. **Check correctness.**
   - Does the code do what the requirement asked?
   - Are edge cases handled? (null, empty, boundary values, zero, negatives)
   - Are error cases handled? (dependency failure, malformed input, DB unavailable)
   - Are there any hardcoded values that should be config? (`localhost`, ports, timeouts)

3. **Check security** (read @rules/security.md for detail):
   - No secrets or tokens in code
   - All user input validated before use
   - No SQL string concatenation
   - Error responses don't leak internal details
   - Sensitive data not logged

4. **Check architecture.**
   - No business logic in controllers/routes
   - No direct DB access in controllers
   - Dependencies injected, not instantiated
   - No duplicate code — searched and confirmed no existing utility
   - Layer structure preserved (controller → service → repository)

5. **Check Java/Python specifics.**
   - Java: No `Optional.get()` — uses `orElseThrow()`
   - Java: `@Valid` present on `@RequestBody` params
   - Java: Constructor injection, not field injection
   - Python: All functions type-annotated
   - Python: No bare `except:` blocks
   - Python: No `print()` — uses `logging`

6. **Check tests.**
   - Unit tests cover new business logic
   - Integration tests use real DB (Testcontainers), not mocks/H2/SQLite
   - At least one unhappy path tested
   - All tests pass (`run tests`)

7. **Check style.**
   - No commented-out code
   - No TODO without a linked ticket
   - Methods under 30 lines
   - Intention-revealing names

8. **Report.** Format findings as:
   - `BLOCKER:` — must fix before merging
   - `SUGGESTION:` — recommended improvement
   - `NIT:` — minor style, non-blocking

   If no issues: "Review passed. Ready to commit."
