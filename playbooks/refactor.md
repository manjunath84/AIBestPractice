# Refactor Playbook

Use this playbook to refactor code while preserving behavior.

## Relevant References
- `rules/general.md`
- `rules/java.md`
- `rules/python.md`
- `rules/testing-general.md`

## Steps
1. Understand the current behavior.
2. Read existing tests. If tests are missing, add them first.
3. Run the existing tests before making any change.
4. Define the refactoring goal:
   - extract method
   - remove duplication
   - rename for clarity
   - introduce a parameter object
   - split a large type
5. Make one change at a time and run tests after each change.
6. Re-check the result against the rule files.
7. Report what changed and why.

## Never Do During a Refactor
- add a new feature
- fix unrelated bugs
- change public contracts without an explicit requirement
