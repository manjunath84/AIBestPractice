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
1. Read `@rules/testing-unit.md`.
2. Write the test BEFORE the implementation.
3. Name the test: `should_<expected_behavior>_when_<condition>`.
4. Run the test and confirm it FAILS with the expected failure.
5. A test that passes before implementation is testing nothing. Fix it before proceeding.

### Step 2: GREEN — Implement to Pass
1. Write the MINIMAL implementation that makes the test pass.
2. Do not add extra logic "while you're at it".
3. Run the test again and confirm it PASSES.
4. Run the full test suite for the module to confirm no regressions.

### Step 3: REFACTOR — Clean Up
1. Read `@rules/general.md`.
2. Check naming, duplication, size, and type-shape improvements.
3. Make cleanups one at a time. Run tests after each change.
4. The refactor is complete when tests still pass and the code is clean.

### Step 4: COMMIT
- Commit the test and implementation together in one commit.

## Common TDD Pitfalls to Avoid
- NEVER write the implementation before the test.
- NEVER skip the "confirm failure" step.
- NEVER mock the class under test.
- NEVER refactor and add features in the same step.
