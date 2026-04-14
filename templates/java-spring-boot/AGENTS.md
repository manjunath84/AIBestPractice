# AGENTS.md

Portable root context file for this Spring Boot project.

## Project Overview

**[PROJECT_NAME]**: [Brief description of what this system does.]

**Stack:**
- Java 21
- Spring Boot 3.x
- PostgreSQL 16
- Maven or Gradle
- JUnit 5, AssertJ, Mockito, Testcontainers

## Architecture

```text
src/
├── main/java/[package]/
│   ├── controller/    # HTTP mapping only
│   ├── service/       # Business logic and orchestration
│   ├── repository/    # Data access only
│   ├── domain/        # Entities, value objects, core models
│   ├── dto/           # Request and response records
│   └── config/        # Application wiring
└── test/java/[package]/
    ├── unit/          # Fast unit tests
    └── integration/   # Full-stack tests with real PostgreSQL
```

## Build and Test Commands

```bash
# Run locally
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev

# Run all tests
./mvnw verify

# Run unit tests only
./mvnw test

# Run a single test class
./mvnw test -Dtest=ClassName
```

## Rules Quick-Reference

| Domain | File |
|--------|------|
| General | `rules/general.md` |
| Java 21+ | `rules/java.md` |
| Spring Boot | `rules/spring-boot.md` |
| Security | `rules/security.md` |
| Unit tests | `rules/testing-unit.md` |
| Integration tests | `rules/testing-integration.md` |
| Database | `rules/database.md` |
| API design | `rules/api-design.md` |
| Git | `rules/git.md` |

## Core Routes
- `playbooks/plan.md`
- `playbooks/apply-rules.md`
- `playbooks/review.md`
- `playbooks/migration-check.md`
- `playbooks/security-check.md`
- `playbooks/senior-agentic-engineer-review.md`

## Implementation Helpers
- `playbooks/tdd-loop.md`
- `playbooks/test.md`

## Reference-Only Playbooks
- `playbooks/refactor.md`
- `playbooks/document.md`
- `playbooks/dependency-audit.md`

## Critical Constraints
- ALWAYS use constructor injection. NEVER use field injection.
- ALWAYS add `@Valid` to `@RequestBody` parameters.
- NEVER use H2 as a stand-in for PostgreSQL in integration tests.
- NEVER call `Optional.get()`. Use `orElseThrow`.
- NEVER return `null` from service methods when absence is a valid outcome.

## Project-Specific Conventions

[Add anything specific to this service that overrides or extends the shared rules.]
