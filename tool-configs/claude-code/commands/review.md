---
name: review
description: Comprehensive code review checklist. Run on any diff before committing or approving a PR.
allowed-tools: Read, Glob, Grep, Bash
---

# /review — Code Review Checklist

Run this checklist on the current diff or the files specified in `$ARGUMENTS`.

## Steps

1. **Get the diff.**
2. **Check correctness.**
3. **Check security** by reading `@rules/security.md`.
4. **Check architecture.**
5. **Check language-specific traps.**
6. **Check tests.**
7. **Report** findings as blocker, suggestion, or nit.
