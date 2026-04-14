# rules/code-review.md
# Checklist and rules for reviewing code — especially AI-generated code.

## Overview
AI generates plausible-looking code that often has subtle defects: missing null checks, security holes,
N+1 queries, wrong HTTP status codes, untested edge cases. This checklist must be applied before
accepting any AI-generated code and before approving any PR.

---

## AI-Generated Code Acceptance Checklist

Run through every item before committing AI-generated code:

### Correctness
- [ ] I have read and understood every line — not just skimmed it.
- [ ] The code does what the original requirement asked, not a plausible-but-wrong interpretation.
- [ ] Edge cases are handled: null inputs, empty collections, boundary values, zero, negative numbers.
- [ ] Error cases are handled: what happens when a dependency fails, when the DB is unavailable, when input is malformed?
- [ ] No hardcoded values that should come from configuration (`localhost`, specific ports, fixed timeouts).

### Security
- [ ] No secrets, credentials, or tokens in code or config files.
- [ ] All user input is validated before use.
- [ ] No SQL constructed by string concatenation.
- [ ] No `eval()` or `exec()` on user-controlled data.
- [ ] Error responses do not leak stack traces or internal details.
- [ ] Sensitive data is not logged.

### Architecture
- [ ] New code follows the existing project's layer structure (controller → service → repository).
- [ ] No business logic in controllers or repository layer.
- [ ] No duplication — searched codebase and confirmed no existing utility does this.
- [ ] Dependencies are injected, not instantiated inside the class.

### Testing
- [ ] There are tests for this code.
- [ ] Tests cover at least one unhappy path.
- [ ] Tests do not mock infrastructure in integration tests (see rules/testing-integration.md).
- [ ] All tests pass locally.

### Quality
- [ ] No commented-out code.
- [ ] No TODO/FIXME/HACK comments without a linked ticket.
- [ ] Method and variable names are intention-revealing.
- [ ] No function exceeds 30 lines.

---

## PR Review Rules

### For Reviewers
- ALWAYS read the PR description before looking at the diff. Understand *why* before reviewing *how*.
- ALWAYS flag issues as: `blocker:` (must fix), `suggestion:` (nice to have), or `nit:` (trivial style).
- NEVER approve a PR you haven't actually read.
- NEVER block a PR on style issues that a linter should enforce.
- ALWAYS acknowledge what the author did well, not just what needs fixing. Why: constructive reviews build trust.
- ALWAYS suggest an alternative when blocking on approach, not just "this is wrong".

### For Authors
- ALWAYS self-review your own diff before requesting review.
- ALWAYS respond to every reviewer comment, even if just "done" or "I disagree because X".
- NEVER make large additional changes to a PR under review without noting them to reviewers.
- ALWAYS check the CI status before merging.

---

## Examples

### Blocking Review Comment — WRONG vs RIGHT

```
# WRONG — vague, no guidance
"This is wrong"
"I don't like this approach"

# RIGHT — specific, actionable, with alternative
"blocker: This constructs SQL by string formatting which is vulnerable to injection.
Use parameterized queries instead:
cursor.execute('SELECT * FROM users WHERE email = %s', (email,))"

"suggestion: This service creates OrderRepository directly in the constructor.
Inject it instead so unit tests don't need a real database."
```

### What to Check in a Diff

```java
// These patterns in AI-generated code ALWAYS warrant a second look:

Optional<User> user = ...;
return user.get();           // ← .get() without isPresent check → NoSuchElementException

catch (Exception e) {}       // ← empty catch → swallowed failure, silent corruption

String sql = "SELECT ... WHERE id = " + id;  // ← SQL injection

@Autowired
private UserRepository repo;  // ← field injection → untestable without Spring context

if (user != null) {          // ← null return instead of Optional
    ...
}
```
