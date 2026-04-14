---
name: test
description: Generate tests for a file or feature following project conventions. Usage: /test path/to/file
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /test — Generate Tests

Generate tests for `$ARGUMENTS` following the project's testing conventions.

## Steps

1. **Read the target file.** Understand what it does: public methods, error paths, dependencies.

2. **Check testing conventions.**
   - Read @rules/testing-unit.md and @rules/testing-general.md.
   - Find existing test files in the same package/module to understand naming and structure patterns.
   - Identify the test framework: JUnit 5 (Java) or pytest (Python).

3. **Determine what to test.**
   - Every public method with business logic
   - All documented edge cases (nulls, empty inputs, boundaries)
   - Every `if` branch in the implementation
   - All exception-throwing paths
   - Any validation logic

4. **Write unit tests first.** Follow AAA (Arrange → Act → Assert):
   - Mock all external dependencies (database, HTTP clients, etc.)
   - Name tests: `should_<expected_behavior>_when_<condition>`
   - Group tests by method under test in a nested class (`@Nested` / `describe`)

5. **Write integration tests** if the file accesses a database or HTTP endpoint:
   - Use Testcontainers (Java) or testcontainers-python (Python) with real PostgreSQL
   - NEVER mock the database in integration tests
   - Test the full vertical slice (HTTP → service → DB)

6. **Run the tests** and fix any failures before reporting done.

7. **Check coverage.** Report coverage for the tested file. If below 80% line coverage, add tests for the uncovered branches.
