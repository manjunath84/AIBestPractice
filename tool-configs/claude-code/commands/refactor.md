---
name: refactor
description: Safe refactoring with test coverage verification. Usage: /refactor path/to/file [goal]
allowed-tools: Read, Glob, Grep, Edit, Bash
---

# /refactor — Safe Refactoring

Refactor `$ARGUMENTS` while preserving behavior.

## Steps

1. **Read the file and its tests.**
2. **Run existing tests.**
3. **Define the refactoring goal.**
4. **Make one change at a time** and run tests after each.
5. **Check the result against rules.**
   - `@rules/general.md`
   - `@rules/java.md`
   - `@rules/python.md`
6. **Report** what changed and why.
