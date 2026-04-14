---
name: migration-check
description: Verify database migrations are backwards compatible and safe before applying.
paths: ["**/migration*", "**/migrations/**", "**/db/migration/**", "**/*.sql", "**/V*.sql"]
user-invocable: true
---

# Migration Check Skill

Verify that a database migration is safe to apply without causing downtime or data loss.

## When This Skill Activates
- A new migration file is created or modified.
- Before running `./mvnw flyway:migrate` or `alembic upgrade head`.

## Checklist

### Backwards Compatibility
- [ ] Does this migration add a NOT NULL column WITHOUT a default value to an existing table?
  - If yes: BLOCKER. Add a default value or make the column nullable initially.
  - Reason: Adding NOT NULL without default fails on existing rows or locks the table.
- [ ] Does this migration drop a column or table that existing code still reads?
  - If yes: BLOCKER. Use the expand/contract pattern — remove the code references first, deploy, then drop.
- [ ] Does this migration rename a column or table?
  - If yes: HIGH RISK. Rename is not backwards compatible. Instead: add new column, migrate data, update code, drop old column — in separate deploys.

### Data Safety
- [ ] Does this migration modify existing data (`UPDATE` statements)?
  - If yes: Verify the `WHERE` clause is correct. Run a `SELECT` with the same `WHERE` first and count rows.
  - Test the `UPDATE` on a non-production database before applying.
- [ ] Does this migration drop data irreversibly?
  - If yes: Is there a backup? Is there a rollback migration?
- [ ] Is the migration idempotent (safe to run twice without error)?

### Performance
- [ ] Does this migration add an index to a large table (> 1M rows)?
  - If yes: Use `CREATE INDEX CONCURRENTLY` (PostgreSQL) to avoid table lock.
- [ ] Does this migration alter a column type on a large table?
  - If yes: This is a full table rewrite. Schedule during low-traffic window or use a phased approach.

### Rollback
- [ ] Is there a corresponding rollback migration (Flyway undo / Alembic `downgrade`)?
- [ ] Has the rollback been tested?

## Commands to Run

```bash
# Java/Flyway — validate all pending migrations
./mvnw flyway:validate

# Python/Alembic — check current state
alembic current
alembic history --verbose

# Test against a real PostgreSQL copy (Testcontainers)
./mvnw test -Dtest=MigrationIT
```

## Report Format
- `BLOCKER:` — migration will cause downtime or data loss
- `WARNING:` — migration is risky, needs careful review
- `PASS:` — migration is safe to apply
