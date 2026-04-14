# Lessons Learned

Running log of AI coding mistakes encountered in real projects — and the rules they generated.
Every entry follows the pattern: **Mistake → Impact → Rule Added → Rule File**.

Update this file whenever AI-assisted coding produces a bug or anti-pattern in any project.
The goal: every mistake is made once, then prevented permanently.

---

## Format
```
| Date | Project | Mistake | Impact | Rule Added | Rule File |
```

---

## Entries

| Date | Project | Mistake | Impact | Rule Added | Rule File |
|------|---------|---------|--------|------------|-----------|
| 2026-04-13 | seed | AI wrote integration tests using H2 in-memory DB instead of PostgreSQL. Tests passed. Production failed on a constraint that H2 doesn't enforce. | Bug reached production. Required hotfix. | "NEVER use H2 or SQLite in integration tests. Use Testcontainers with real PostgreSQL." | rules/testing-integration.md |
| 2026-04-13 | seed | AI called `Optional.get()` without checking `isPresent()`. Passed code review because it "looks fine". Crashed on the first user with no profile. | `NoSuchElementException` in production, null profile case untested. | "NEVER call `Optional.get()`. ALWAYS use `orElseThrow(SpecificException::new)`." | rules/java.md |
| 2026-04-13 | seed | AI omitted `@Valid` on a `@RequestBody` parameter in a Spring controller. Bean Validation annotations on the DTO were silently ignored. Invalid data reached the service. | Data integrity violation. Invalid orders inserted into DB. | "ALWAYS add `@Valid` to `@RequestBody` parameters. Without it, validation is silently skipped." | rules/spring-boot.md |
| 2026-04-13 | seed | AI generated a service with field injection (`@Autowired` on a field). Unit tests required a Spring context to run, making them 10x slower. | Test suite ran in 4 minutes instead of 30 seconds. Developers stopped running tests locally. | "ALWAYS use constructor injection with `final` fields. NEVER use field injection." | rules/spring-boot.md |
| 2026-04-13 | seed | AI generated a `for` loop over a list of orders that accessed `order.getUser().getName()` inside the loop, triggering a lazy-load query per order. 1000 orders = 1001 queries. | API endpoint timed out under normal load. | "NEVER trigger lazy-loaded associations inside loops. Use JOIN FETCH or `selectinload`." | rules/performance.md, rules/database.md |
| 2026-04-13 | seed | AI added a NOT NULL column without a default value in a Flyway migration. Migration failed on the staging database because existing rows had no value for the new column. | Deployment rolled back. 2-hour incident. | "NEVER add a NOT NULL column without a default value. Make it nullable initially, backfill, then add NOT NULL constraint." | rules/database.md |
| 2026-04-13 | seed | AI wrote unit tests with deeply mocked service chains (`when(a.call()).thenReturn(mock)` 5 levels deep). When the real implementation changed, all tests still passed. Bug only found in manual testing. | 3-hour debugging session. Tests gave false confidence. | "NEVER mock more than one level of dependency. If a test requires deep mocking, it's testing the wrong thing — write an integration test instead." | rules/testing-unit.md |
| 2026-04-13 | seed | AI used `Any` type for a function that receives user input in a Python FastAPI handler. Bypassed type checking. A dict was passed where a Pydantic model was expected. | `AttributeError` in production on the first non-trivial request. | "NEVER use `Any` type for user input. ALWAYS use Pydantic models at API boundaries." | rules/python.md, rules/fastapi.md |
| 2026-04-13 | seed | AI hardcoded `http://localhost:8080` as the payment service URL in a service class. Worked in dev, failed in all other environments. | QA environment broken for 1 day until the hardcoded URL was found. | "NEVER hardcode `localhost` or environment-specific URLs in source code. ALWAYS read from configuration." | rules/general.md |
| 2026-04-13 | seed | AI created a new `StringUtils` class with 6 methods, 3 of which already existed in Apache Commons Lang and 2 more in the existing project's `util/` package. | Code duplication, maintenance burden, tests for already-tested functionality. | "ALWAYS search the existing codebase AND standard libraries before creating a new utility. Duplication is the #1 AI anti-pattern." | rules/general.md |

---

## How to Add an Entry

1. Identify the mistake: what exactly did AI generate that was wrong?
2. Identify the impact: what actually broke, and how was it caught?
3. Identify the rule: write it in ALWAYS/NEVER language.
4. Identify the rule file: which file in `rules/` should contain it?
5. Add the rule to the rule file.
6. Add an entry to this table.
7. Run `./scripts/sync.sh` to propagate the updated rule to all linked projects.
