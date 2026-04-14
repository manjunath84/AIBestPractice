# Review Playbook

Run this playbook on a diff before committing or approving a change.

## Relevant References
- `rules/security.md`
- `rules/code-review.md`
- language and framework rule files for the changed code

## Steps
1. Review the diff.
2. Check correctness:
   - does it match the requirement
   - are edge cases handled
   - are failures handled
3. Check security:
   - no secrets in code
   - input is validated
   - no unsafe SQL construction
   - error responses do not leak internals
4. Check architecture:
   - no business logic in transport layers
   - no data access in controllers or routers
   - no duplicate utilities
5. Check language-specific traps:
   - Java: `Optional.get()`, missing `@Valid`, field injection
   - Python: missing type hints, bare `except:`, `print()`
6. Check tests:
   - new logic is covered
   - at least one unhappy path is tested
   - integration tests use real infrastructure where required
7. Check source-of-truth discipline:
   - if the change touched rules, workflows, generators, adapters, or support claims, the authoritative source changed first
   - if the PR is non-trivial under the RFC definition, a PR explainer exists and matches the diff
8. Report findings as blocker, suggestion, or nit.

## Review Standard
If there are no issues, say so explicitly and still mention any residual testing gap or unverified area.
