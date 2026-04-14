# rules/testing-general.md
# Shared testing rules that apply to both unit and integration tests.

## Overview
These rules cover the TDD workflow, naming, coverage thresholds, and test quality concerns
that apply regardless of whether you are writing unit or integration tests.
For mocking philosophy, see testing-unit.md (mocks allowed) vs testing-integration.md (no mocks).

---

## Rules

### TDD Workflow
- ALWAYS write a failing test before writing implementation code. Why: ensures the test actually tests something.
- ALWAYS run the test and confirm it FAILS before implementing. A test that passes before implementation is testing nothing.
- ALWAYS make the test pass with the simplest correct implementation, then refactor.
- NEVER write production code without a failing test driving it (except exploratory spikes, which are deleted before committing).

### Coverage
- ALWAYS maintain ≥ 80% line + branch coverage for unit tests (enforced in CI).
- ALWAYS maintain ≥ 60% line coverage for integration tests.
- NEVER use coverage suppression (`// noinspection`, `# pragma: no cover`) to hide untested code without a documented reason.
- NEVER write tests purely to inflate coverage numbers. Coverage is a side effect of good tests, not a goal.

### Test Naming
- ALWAYS name tests as: `should_<expected_result>_when_<condition>`.
- ALWAYS group tests by the method or behavior under test using nested classes or `describe` blocks.
- NEVER use `test1`, `testSomething`, `happyPath` as test names without context.

### Test Independence
- ALWAYS design tests to run in any order. Tests MUST NOT depend on each other's side effects.
- ALWAYS reset shared state (database, caches, static fields) before or after each test.
- NEVER use `@BeforeAll` or session-level setup to set data that individual tests then modify.

### Test Quality
- ALWAYS test the failure cases as carefully as the success cases.
- ALWAYS provide at least one test per `if` branch in production code.
- NEVER write tests that assert only that "no exception was thrown" — assert the actual outcome.
- ALWAYS use domain-specific assertion libraries: AssertJ (Java), pytest `assert` with descriptive messages (Python).
- NEVER use `assertTrue(result.contains("foo"))` — use `assertThat(result).contains("foo")` for better failure messages.

### Fixtures and Test Data
- ALWAYS use builder patterns or factory functions to create test data. NEVER duplicate object construction across tests.
- ALWAYS use realistic test data (real-looking names, emails, amounts). Avoid `foo`, `bar`, `123`.
- NEVER reuse production data or fixtures as test fixtures (separation of environments).

### CI Enforcement
- ALWAYS run tests in CI on every push and pull request.
- ALWAYS fail the build if test coverage drops below threshold.
- ALWAYS run unit tests and integration tests in separate stages (unit tests run first — they are faster).

---

## Examples

### TDD Workflow

```java
// Step 1: Write failing test FIRST
@Test
void should_throw_when_discount_exceeds_100_percent() {
    // This test fails because DiscountCalculator doesn't exist yet
    assertThatThrownBy(() -> new DiscountCalculator(101.0))
        .isInstanceOf(IllegalArgumentException.class)
        .hasMessageContaining("Discount cannot exceed 100%");
}

// Step 2: Write MINIMAL implementation to make it pass
public DiscountCalculator(double percentage) {
    if (percentage > 100) throw new IllegalArgumentException("Discount cannot exceed 100%");
    this.percentage = percentage;
}

// Step 3: Refactor — now safe because the test guards regressions
```

### Assertion Quality — WRONG vs RIGHT

```java
// WRONG — passes even if result is wrong type of empty collection
assertTrue(result.isEmpty());
assertNotNull(user);

// RIGHT — descriptive failure messages
assertThat(result).isEmpty();
assertThat(user)
    .isNotNull()
    .extracting(User::getName, User::getEmail)
    .containsExactly("Alice", "alice@example.com");
```

```python
# WRONG
assert result is not None
assert result["status"] == "ok"

# RIGHT — descriptive
assert result is not None, f"Expected a result but got None for input {input_data}"
assert result.status == "ok", f"Expected status 'ok' but got '{result.status}'"
```

### Test Data Builder — WRONG vs RIGHT

```java
// WRONG — duplicated construction across 20 tests
User user = new User();
user.setName("Alice");
user.setEmail("alice@example.com");
user.setRole(Role.ADMIN);

// RIGHT — builder / factory
User user = UserTestBuilder.aUser()
    .withName("Alice")
    .withEmail("alice@example.com")
    .asAdmin()
    .build();
```
