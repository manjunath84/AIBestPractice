# rules/testing-integration.md
# Integration test rules. Mocking IS FORBIDDEN in integration tests. See testing-unit.md for the opposite.

## Overview
Integration tests verify that multiple real components work together correctly — real database,
real HTTP client, real message broker. Mocks would defeat the purpose and give false confidence.

The cardinal rule: **NEVER mock in integration tests.**

Reason: The most expensive production bugs come from mock/real divergence — the mock said it worked,
the real system didn't. Integration tests exist precisely to catch that gap.

---

## Rules

### Infrastructure
- ALWAYS use Testcontainers (Java/Python) to spin up real database, Redis, Kafka, etc. instances per test run.
- NEVER use an in-memory database (H2, SQLite) as a stand-in for PostgreSQL/MySQL in integration tests. They have different behavior for constraints, sequences, and JSON.
- ALWAYS start containers once per test class (not per test method) using `@Container` + `static` (Java) or session-scoped fixtures (Python/pytest).
- ALWAYS apply migrations (Flyway/Liquibase/Alembic) to the test database before tests run.

### No Mocks
- NEVER mock database repositories, HTTP clients, or message brokers in integration tests.
- NEVER use `@MockBean` (Spring) to replace infrastructure components in `@SpringBootTest` tests.
- ALWAYS use real beans wired by the real application context.
- Exception: ONLY mock external third-party services (payment gateways, SMS providers) using WireMock/responses, because spinning up a real payment gateway is not feasible.

### Scope and Speed
- ALWAYS test the full vertical slice: HTTP request → service → repository → database → response.
- NEVER test individual layers in isolation in integration tests — that is what unit tests are for.
- ALWAYS use a dedicated test database schema or database. NEVER run integration tests against a shared/dev database.
- ALWAYS clean up test data after each test (use transactions that roll back, or `@Transactional` test + rollback, or `TRUNCATE` in fixtures).

### Naming and Organization
- ALWAYS suffix integration test classes with `IT` (Java convention) or `_integration_test.py` / mark with `@pytest.mark.integration`.
- ALWAYS run integration tests in a separate CI stage from unit tests.
- NEVER let integration test count grow beyond 20% of total test count. If it does, move logic to unit tests.

### Assertions
- ALWAYS assert the full response structure — status code, body fields, headers — not just that "no exception was thrown".
- ALWAYS assert the database state after mutation operations (insert/update/delete).

---

## Examples

### Testcontainers Setup — Java

```java
// WRONG — H2 in-memory "pretending" to be PostgreSQL
@SpringBootTest
@AutoConfigureTestDatabase(replace = Replace.ANY)  // silently uses H2
class UserRepositoryIT { ... }

// RIGHT — real PostgreSQL via Testcontainers
@SpringBootTest
@Testcontainers
class UserRepositoryIT {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16")
            .withDatabaseName("testdb")
            .withUsername("test")
            .withPassword("test");

    @DynamicPropertySource
    static void overrideProps(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
    }

    @Test
    void should_persist_and_retrieve_user() {
        // Uses real PostgreSQL — no mocks
        User saved = userRepository.save(new User("Alice", "alice@example.com"));
        Optional<User> found = userRepository.findByEmail("alice@example.com");
        assertThat(found).isPresent().get().extracting(User::getName).isEqualTo("Alice");
    }
}
```

### Testcontainers Setup — Python (pytest)

```python
# WRONG — SQLite masquerading as PostgreSQL
@pytest.fixture
def db():
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(engine)
    yield engine

# RIGHT — real PostgreSQL via testcontainers-python
import pytest
from testcontainers.postgres import PostgresContainer

@pytest.fixture(scope="session")
def postgres_container():
    with PostgresContainer("postgres:16") as pg:
        yield pg

@pytest.fixture(scope="session")
def db_engine(postgres_container):
    engine = create_engine(postgres_container.get_connection_url())
    run_alembic_migrations(engine)  # apply real migrations
    return engine

def test_should_persist_and_retrieve_user(db_session):
    user = User(name="Alice", email="alice@example.com")
    db_session.add(user)
    db_session.commit()

    found = db_session.query(User).filter_by(email="alice@example.com").first()
    assert found is not None
    assert found.name == "Alice"
```

### No MockBean — WRONG vs RIGHT

```java
// WRONG — @MockBean defeats the integration test
@SpringBootTest
class OrderServiceIT {
    @MockBean
    private OrderRepository orderRepository;  // NOT a real integration test!

    @Test
    void should_create_order() {
        when(orderRepository.save(any())).thenReturn(mockOrder);
        ...
    }
}

// RIGHT — real repository, real DB (Testcontainers above)
@SpringBootTest
@Testcontainers
class OrderServiceIT {
    @Autowired
    private OrderService orderService;  // real, wired to real repo + real DB

    @Test
    @Transactional
    void should_create_order_and_persist_it() {
        OrderRequest req = new OrderRequest(productId, 3);
        Order created = orderService.createOrder(req);
        assertThat(orderRepository.findById(created.id())).isPresent();
    }
}
```
