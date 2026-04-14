---
name: refactor
description: Safe refactoring with test coverage verification. Usage: /refactor path/to/file [goal]
allowed-tools: Read, Glob, Grep, Edit, Bash
---

# /refactor — Safe Refactoring

Refactor `$ARGUMENTS` while preserving behavior. Always test-driven.

## Steps

1. **Understand the current behavior.** Read the file and its existing tests. If tests are missing, run `/test` first — NEVER refactor untested code.

2. **Run existing tests.** Confirm they all pass before making any changes. If tests fail before you start, stop and report the failures.

3. **Define the refactoring goal** (from $ARGUMENTS or ask):
   - Extract method/function (function > 30 lines)
   - Remove duplication (same logic in 2+ places)
   - Rename for clarity
   - Introduce parameter object (> 3 params)
   - Apply Java record / Python dataclass for data carriers
   - Split a large class/module

4. **Make one change at a time.** After each change, run the tests. NEVER make multiple unrelated changes in one pass.

5. **Verify behavior is preserved.** Run the full test suite for the affected module. The refactor is complete only when:
   - All pre-existing tests still pass
   - No new test failures introduced
   - Code coverage did not decrease

6. **Check the result against rules.**
   - Read @rules/general.md: functions under 30 lines, intention-revealing names, no commented-out code
   - For Java: read @rules/java.md — use records where appropriate
   - For Python: read @rules/python.md — type hints, dataclasses

7. **Report.** List what changed and why. Include before/after line counts for extracted methods.

## Refactoring is NEVER the right moment to:
- Add new features
- Fix unrelated bugs
- Change test assertions
- Modify public API contracts
