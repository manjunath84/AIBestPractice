# TDD Loop Playbook

Use this workflow for every piece of new business logic.

## Relevant References
- `rules/testing-unit.md`
- `rules/testing-general.md`
- `rules/general.md`

## Step 1: Red
1. Write the failing test first.
2. Name the test for the behavior and condition.
3. Run the test and confirm it fails for the expected reason.

## Step 2: Green
1. Write the minimum implementation that makes the test pass.
2. Run the focused test again.
3. Run the module or package test suite to catch regressions.

## Step 3: Refactor
1. Clean up naming, duplication, and structure.
2. Re-run tests after each cleanup.
3. Stop when the code is simpler and the tests still pass.

## Step 4: Commit
- Commit the implementation and the tests together.
- Keep the commit focused on one behavior.

## Pitfalls
- NEVER implement before the test exists.
- NEVER skip the “confirm failure” step.
- NEVER mock the class under test.
- NEVER add extra features during the refactor step.
