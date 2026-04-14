---
name: test
description: Generate tests for a file or feature following project conventions. Usage: /test path/to/file
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /test — Generate Tests

Generate tests for `$ARGUMENTS` following the project's testing conventions.

## Steps

1. **Read the target file.**
2. **Check testing conventions.**
   - Read `@rules/testing-unit.md` and `@rules/testing-general.md`.
   - Find nearby tests.
   - Identify the test framework in use.
3. **Determine what to test.**
   - public methods with business logic
   - validation paths
   - unhappy paths
   - exception paths
4. **Write unit tests first.**
5. **Write integration tests** if the file crosses database or HTTP boundaries.
6. **Run the tests** and fix failures before reporting done.
7. **Check coverage** and note anything still untested.
