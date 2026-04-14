# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

---

## WHAT — What this project is

**[PROJECT_NAME]** is a [brief description] built with Spring Boot.

**Stack:**
- Java 21 (records, sealed types, virtual threads)
- Spring Boot 3.x (Spring MVC, Spring Data JPA, Spring Security)
- PostgreSQL 16
- Maven (or Gradle — update this)
- JUnit 5, Mockito, AssertJ, Testcontainers

**Structure:**
```
src/
├── main/java/[com.example.project]/
│   ├── controller/    # @RestController — HTTP mapping only
│   ├── service/       # Business logic, @Service
│   ├── repository/    # Spring Data JPA repositories
│   ├── domain/        # JPA entities, domain models
│   ├── dto/           # Request/response records
│   └── config/        # Spring configuration classes
└── test/java/[com.example.project]/
    ├── unit/          # Fast unit tests, no Spring context
    └── integration/   # @SpringBootTest + Testcontainers (suffix: IT)
```

---

## WHY — Why this project exists

[One paragraph explaining the business problem this solves.]

---

## HOW — How to work on this project

### Build and run
```bash
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
# App starts at http://localhost:8080
# Swagger UI: http://localhost:8080/swagger-ui.html
```

### Run tests
```bash
./mvnw verify              # unit + integration tests (requires Docker)
./mvnw test                # unit tests only (fast, no Docker)
./mvnw test -Dtest=ClassName  # single test class
```

### Required environment variables
```
DB_URL=jdbc:postgresql://localhost:5432/[dbname]
DB_USERNAME=
DB_PASSWORD=
```
Copy `.env.example` to `.env` and fill in values.

---

## Rules — ALWAYS read before editing

| Domain | Rule file |
|--------|-----------|
| General | @rules/general.md |
| Java 21+ | @rules/java.md |
| Spring Boot | @rules/spring-boot.md |
| Security | @rules/security.md |
| Unit tests | @rules/testing-unit.md |
| Integration tests | @rules/testing-integration.md |
| Database | @rules/database.md |
| API design | @rules/api-design.md |
| Git | @rules/git.md |

## Critical constraints
- ALWAYS use constructor injection — NEVER field injection.
- ALWAYS add `@Valid` to `@RequestBody` parameters — without it, Bean Validation is silent.
- NEVER use H2 in integration tests — use Testcontainers with real PostgreSQL.
- NEVER use `Optional.get()` — always `orElseThrow(SpecificException::new)`.
- NEVER return `null` from service methods — use `Optional<T>`.
