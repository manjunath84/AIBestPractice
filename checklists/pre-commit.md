# Pre-Commit Checklist

Run before every `git commit`. Takes under 2 minutes.

## Code Quality
- [ ] `./mvnw test` or `uv run pytest tests/unit/` passes (zero failures)
- [ ] No commented-out code in the diff
- [ ] No TODO/FIXME without a linked ticket number
- [ ] No `System.out.println` (Java) or `print()` (Python) for diagnostics

## Java-Specific
- [ ] No `Optional.get()` without `orElseThrow()`
- [ ] `@Valid` present on all `@RequestBody` parameters
- [ ] All injected dependencies use constructor injection

## Python-Specific
- [ ] All new functions have type hints on parameters and return type
- [ ] No bare `except:` blocks
- [ ] No `Any` type without a comment

## Security
- [ ] No secrets, tokens, or passwords in the diff
- [ ] No hardcoded `localhost` or environment-specific URLs

## Git Hygiene
- [ ] Commit message follows Conventional Commits: `type(scope): description`
- [ ] Single logical change per commit
- [ ] No generated files, compiled artifacts, or `.env` in the diff
