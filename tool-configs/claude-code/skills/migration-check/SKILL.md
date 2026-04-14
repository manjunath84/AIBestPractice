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
- [ ] Does this migration drop a column or table that existing code still reads?
- [ ] Does this migration rename a column or table?

### Data Safety
- [ ] Does this migration modify existing data?
- [ ] Does this migration drop data irreversibly?
- [ ] Is the migration idempotent?

### Performance
- [ ] Does this migration add an index to a large table?
- [ ] Does this migration alter a column type on a large table?

### Rollback
- [ ] Is there a rollback path?
- [ ] Has the rollback been tested?
