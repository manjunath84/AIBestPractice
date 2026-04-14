# rules/documentation.md
# Documentation rules: when to document, how to document, ADRs, and README standards.

## Overview
Documentation has two failure modes: too little (code is opaque) and too much (comments lie because
they're not updated with the code). These rules define exactly what to document and what to skip.

---

## Rules

### What to Document
- ALWAYS document *why* a non-obvious decision was made, not *what* the code does.
- ALWAYS document public API contracts (method signature, parameters, return value, exceptions thrown) for library/shared module boundaries.
- ALWAYS write an Architecture Decision Record (ADR) for any significant technical decision: framework choice, database choice, auth approach, async vs sync.
- ALWAYS document non-obvious environment setup requirements in the project README.
- ALWAYS document known limitations and workarounds for existing bugs or third-party quirks.

### What NOT to Document
- NEVER write comments that repeat what the code says (e.g., `// increment counter` above `count++`).
- NEVER write Javadoc/docstrings for self-explanatory methods like `getUserById(int id)`.
- NEVER document implementation details that will change — document the *contract*, not the *mechanism*.
- NEVER leave TODO comments without a linked ticket. Either fix it now or create a ticket and reference it.

### README Standards
- ALWAYS include in every project README:
  1. What the project does (one paragraph)
  2. Prerequisites (runtime versions, required tools)
  3. How to build and run locally (exact commands that work on a clean machine)
  4. How to run tests
  5. How to deploy (or link to deployment docs)
- NEVER include tutorials, architecture diagrams, or full API docs in the README — link to dedicated docs.
- ALWAYS keep README commands verified: a README with broken `Getting Started` commands is worse than no README.

### Architecture Decision Records (ADRs)
- ALWAYS store ADRs in `docs/adr/` as numbered Markdown files: `001-use-postgresql.md`.
- ALWAYS include in every ADR: Context, Decision, Consequences (positive and negative).
- ALWAYS write ADRs when the decision is made, not retroactively. Why: the context is fresh.
- NEVER modify an accepted ADR retroactively. Supersede it with a new ADR that references the old one.

### API Documentation
- ALWAYS use OpenAPI/Swagger annotations (Spring) or FastAPI's built-in schema generation for REST APIs.
- ALWAYS document request/response examples in OpenAPI, not just field descriptions.
- ALWAYS document error response codes and their meaning.
- NEVER manually write API docs in Markdown when a code-generated alternative exists.

---

## Examples

### ADR Format

```markdown
# ADR-003: Use PostgreSQL as the primary database

## Status
Accepted (2025-04-13)

## Context
We need a relational database. The team has experience with both PostgreSQL and MySQL.
We need JSON column support for unstructured product metadata.

## Decision
Use PostgreSQL 16. Its JSONB column type, full-text search, and advisory locks
meet current requirements without additional infrastructure.

## Consequences
+ Native JSONB queries avoid a separate document store.
+ Full-text search via tsvector postpones Elasticsearch dependency.
- MySQL-familiar team members have a short learning curve.
- We cannot use MySQL-specific features like generated columns (pre-8.0 syntax).
```

### README Build Section — WRONG vs RIGHT

```markdown
# WRONG — vague, broken instructions
## Setup
Install the dependencies and run the app.
Make sure you have Java installed.

# RIGHT — exact, verifiable
## Prerequisites
- Java 21 (verify: `java -version`)
- Docker 24+ (for Testcontainers in tests)

## Run locally
```bash
./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
# App starts at http://localhost:8080
# Swagger UI: http://localhost:8080/swagger-ui.html
```

## Run tests
```bash
./mvnw verify          # unit + integration tests
./mvnw test            # unit tests only
```
```

### Comment — WRONG vs RIGHT

```java
// WRONG — describes what, not why
// Loop through users and send email
for (User user : users) {
    emailService.sendWeeklyDigest(user);
}

// RIGHT — explains why the non-obvious constraint exists
// Send digest in sequence, not parallel: the email provider rate-limits to
// 10 req/s and batch endpoints are unavailable on the free tier (PROJ-445).
for (User user : users) {
    emailService.sendWeeklyDigest(user);
}
```
