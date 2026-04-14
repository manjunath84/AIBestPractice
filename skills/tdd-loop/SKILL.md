---
name: tdd-loop
description: TDD workflow — write failing test, implement to pass, refactor. Activated when writing new business logic.
paths: ["**/*Service*", "**/*service*", "**/*Controller*", "**/*router*", "**/*repository*"]
user-invocable: true
---

# TDD Loop Skill

Use this workflow for every piece of new business logic. The loop: **Red → Green → Refactor**.

## When This Skill Activates
- Writing a new service method, controller endpoint, or repository query.
- Adding logic to an existing method that currently has no test coverage.
- Fixing a bug (write a failing test that reproduces it first).

## The Loop

### Step 1: RED — Write a Failing Test
1. Read @rules/testing-unit.md.
2. Write the test BEFORE the implementation.
3. Name the test: `should_<expected_behavior>_when_<condition>`.
4. Run the test and confirm it FAILS with the expected failure (not a compile error or unrelated error).
   ```bash
   # Java
   ./mvnw test -Dtest=ClassName#methodName
   # Python
   uv run pytest tests/unit/test_file.py::test_name -v
   ```
5. A test that passes before implementation is testing nothing. Fix it before proceeding.

### Step 2: GREEN — Implement to Pass
1. Write the MINIMAL implementation that makes the test pass.
2. Do not add extra logic "while you're at it" — only what the test requires.
3. Run the test again and confirm it PASSES.
4. Run the full test suite for the module to confirm no regressions.

### Step 3: REFACTOR — Clean Up
1. Read @rules/general.md.
2. Check:
   - Is the new method under 30 lines?
   - Are names intention-revealing?
   - Is there any duplication with existing code?
   - For Java: can a data carrier be expressed as a `record`?
   - For Python: are all type hints present?
3. Make cleanups one at a time. Run tests after each change.
4. The refactor is complete when tests still pass and the code is clean.

### Step 4: COMMIT
- Commit the test and implementation together in one commit.
- Format: `test(module): add failing test for X` → `feat(module): implement X`
- Or combine: `feat(module): add X with tests`

## Common TDD Pitfalls to Avoid
- NEVER write the implementation before the test — the test will be biased toward the implementation.
- NEVER skip the "confirm failure" step — a test that passes vacuously proves nothing.
- NEVER mock the class under test.
- NEVER refactor and add features in the same step.
