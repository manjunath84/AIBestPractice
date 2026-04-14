# AI Code Acceptance Checklist

Run before accepting any AI-generated code into the codebase.
This is the single most important checklist in this repository.

## The Cardinal Rule
NEVER accept AI-generated code without reading and understanding every line.
AI generates plausible-looking code that is often subtly wrong. You are responsible for what you commit.

---

## Understanding (non-negotiable)
- [ ] I have read every line of the generated code
- [ ] I can explain what each function does and why
- [ ] I understand the data flow: where data comes from, how it's transformed, where it goes
- [ ] I have verified the code does what the requirement asked — not a plausible-but-different interpretation

## Correctness
- [ ] Edge cases are handled: null, empty collection, zero, negative numbers, boundary values
- [ ] Error cases are handled: dependency fails, DB unavailable, invalid input
- [ ] No hardcoded values that should be config (`localhost`, ports, timeouts, magic numbers)
- [ ] Return types match what callers expect

## Java-Specific Traps
- [ ] No `Optional.get()` — must use `orElseThrow(SpecificException::new)`
- [ ] `@Valid` present on all `@RequestBody` parameters
- [ ] Constructor injection used (not `@Autowired` on fields)
- [ ] Exceptions are not swallowed (no empty `catch` blocks)
- [ ] Logging uses parameterized format, not string concatenation
- [ ] No `System.out.println`

## Python-Specific Traps
- [ ] All parameters and return types are annotated
- [ ] No bare `except:` — always specifies exception type
- [ ] No `Any` type without a documented reason
- [ ] No `print()` for diagnostics — uses `logging`
- [ ] No `eval()` or `exec()` on external input
- [ ] Separate Pydantic models for request, response, and ORM

## Security (see rules/security.md)
- [ ] No secrets or tokens in code
- [ ] All user input validated at the boundary
- [ ] No SQL string concatenation
- [ ] Error responses don't leak internal details

## Architecture
- [ ] No business logic in controllers/routes
- [ ] No new utility class that duplicates existing functionality
- [ ] Layer boundaries respected (controller → service → repository)

## Tests
- [ ] There are tests for this code
- [ ] Tests cover at least one unhappy path
- [ ] Integration tests use real DB, not mocks/H2
- [ ] All tests pass

## Agentic Execution
- [ ] If this is a non-trivial change under the RFC definition, there is a reviewed written plan before implementation
- [ ] Acceptance criteria are machine-checkable wherever possible
- [ ] Verification commands or screenshots are written down
- [ ] If this change touches rules, workflows, generators, adapters, or support claims, the authoritative source changed before routing docs or adapters
- [ ] If this will open a non-trivial PR under the RFC definition, a PR explainer is drafted before the PR opens
- [ ] If another run or agent may continue this work, there is a clear handoff note
- [ ] For multi-step autonomous work, I reviewed the change with `playbooks/senior-agentic-engineer-review.md`

---

## The 30-Second Scan
If you're in a hurry, run these commands on the generated files:

```bash
# Java
grep -n "\.get()" file.java          # Optional.get() calls
grep -n "@Autowired" file.java        # field injection
grep -n "catch (Exception e) {}" file.java  # swallowed exceptions
grep -n "System.out" file.java        # console output

# Python
grep -n "except:" file.py             # bare except
grep -n ": Any" file.py               # Any type
grep -n "print(" file.py              # console output
grep -n "eval(\|exec(" file.py        # code execution
```

If any of these match in non-test code, investigate before accepting.
