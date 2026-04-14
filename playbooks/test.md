# Test Generation Playbook

Generate tests for a file, module, or feature using the project’s testing conventions.

## Relevant References
- `rules/testing-unit.md`
- `rules/testing-integration.md`
- `rules/testing-general.md`

## Steps
1. Read the target implementation and existing tests.
2. Determine the test style already used in the codebase.
3. Identify what must be covered:
   - public methods with business logic
   - validation paths
   - unhappy paths
   - exception paths
   - boundary values
4. Write unit tests first:
   - mock external dependencies
   - keep the class under test real
   - use clear, behavior-focused names
5. Add integration tests when the code crosses process, database, or HTTP boundaries.
6. Run the relevant tests and fix failures before reporting done.
7. Report remaining coverage gaps if any still exist.

## Minimum Output
- the tests written
- the command used to run them
- the observed pass or fail result
