# Bug Fixing Workflow

The standard workflow for diagnosing and fixing bugs with AI assistance.

**Phases:** Reproduce → Root Cause → Fix → Regression Test → Ship

---

## Phase 1: Reproduce

NEVER fix a bug you cannot reproduce. A fix without reproduction is a guess.

1. **Write a failing test that reproduces the bug.** This is the reproduction.
   - If the bug is in business logic: write a unit test.
   - If the bug is in an API endpoint: write an integration test with the exact request/response that fails.
   - If the bug is UI: capture a screenshot of the broken state.

2. **Confirm the test fails.** Run it. See the failure. Note the exact error message.

3. **Commit the failing test** before fixing:
   ```bash
   git commit -m "test(module): add failing test reproducing bug PROJ-XXX"
   ```
   Why: proves the bug existed, proves the fix works, prevents regression.

---

## Phase 2: Root Cause

NEVER fix the symptom without understanding the cause.

1. Provide the exact error to the assistant or debugger: error message + stack trace + relevant context.
2. Use `git log --oneline --all -- path/to/file` to find when the file last changed.
3. Use `git bisect` to find which commit introduced the bug (for regressions).
4. If the fix is non-trivial under the RFC definition, write and review a short plan before implementation.
5. Ask for the root cause before requesting a fix.
6. Understand and agree on the root cause before writing any fix.

Common root causes in Java/Python AI-generated code:
- `Optional.get()` without `isPresent()` check → `NoSuchElementException`
- Missing `@Valid` on request body → invalid data reaches service without validation
- N+1 query in a loop → timeout under load
- Missing null check → `NullPointerException` / `AttributeError`
- Integration test used H2 but production uses PostgreSQL → bug only appears in prod
- Config read at class init instead of at runtime → picks up wrong value

---

## Phase 3: Fix

1. Make the minimal change that fixes the root cause. NEVER over-engineer a bug fix.
2. Run the failing test from Phase 1. It must now PASS.
3. Run the full test suite. Zero new failures allowed.
4. Use `playbooks/security-check.md` if the fix touches input handling or authentication.

---

## Phase 4: Regression Test

1. The failing test from Phase 1 is your regression test. It is already committed.
2. Add additional edge case tests if the root cause analysis revealed related gaps.
3. Run the full test suite one more time: `./mvnw verify` or `uv run pytest`.

---

## Phase 5: Ship

1. If the fix is non-trivial under the RFC definition, draft a PR explainer before opening the PR. Save it to `docs/learn/prs/[bug-or-branch].md`.
2. Create a PR: `fix(module): [short description of what was fixed]`
3. PR description MUST include:
   - What was broken (symptoms)
   - Root cause (1–2 sentences)
   - How the fix addresses the root cause
   - Link to the ticket
4. If the fix changed a workflow, rule, or support claim, update the authoritative source before routing docs or adapters.
5. Run `playbooks/review.md` on the diff.
6. Merge and deploy.
7. If this bug was caused by an AI anti-pattern, record it in `lessons/lessons.md`.

---

## When to Escalate

Stop and escalate to the user when:
- After 2 failed fix attempts the bug persists
- The root cause requires changing a public API contract
- The fix requires a database migration
- The bug affects data integrity (data was corrupted)
