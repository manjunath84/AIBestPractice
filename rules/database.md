# rules/database.md
# Database rules: migrations, naming, indexing, and backwards compatibility.

## Overview
Database mistakes are the costliest to fix in production. These rules prevent the common classes:
non-reversible migrations, missing indexes, naming inconsistency, and N+1 queries.

---

## Rules

### Migrations
- ALWAYS use a migration tool: Flyway or Liquibase (Java), Alembic (Python). NEVER modify the schema by running SQL directly in production.
- ALWAYS write migrations in both forward (up) and backward (down) directions. A migration without a rollback is an incident waiting to happen.
- ALWAYS test migrations against a real copy of the production schema in CI using Testcontainers (see rules/testing-integration.md).
- NEVER modify an existing migration that has already been applied to any environment. Create a new migration instead.
- ALWAYS apply migrations before deploying code that depends on them (schema first, then code).
- NEVER deploy migrations and code changes in the same deployment that removes a column or table — use the expand/contract pattern.

### Backwards Compatibility (Expand/Contract)
- ALWAYS use the expand/contract pattern for breaking schema changes:
  1. **Expand**: Add the new column/table (nullable or with default). Deploy old code + new schema.
  2. **Migrate**: Backfill data. Deploy new code that writes to both old and new.
  3. **Contract**: Remove the old column/table once old code no longer reads it.
- NEVER drop a column in the same migration that adds its replacement. Old code will break instantly.
- ALWAYS make new columns nullable or give them a default value in the migration. NEVER add a NOT NULL column without a default to an existing table — it will fail or lock the table.

### Naming
- ALWAYS use `snake_case` for all database object names: tables, columns, indexes, constraints.
- ALWAYS use singular nouns for table names: `user`, `order`, `product` (not `users`, `orders`).
  - Exception: if your team has an established plural convention, document it in project CLAUDE.md.
- ALWAYS name foreign key columns `{referenced_table}_id`: `user_id`, `order_id`.
- ALWAYS name indexes `idx_{table}_{columns}`: `idx_order_user_id`, `idx_product_sku`.
- ALWAYS name unique constraints `uq_{table}_{columns}`: `uq_user_email`.
- ALWAYS name foreign key constraints `fk_{table}_{column}_{referenced_table}`.
- ALWAYS name check constraints `chk_{table}_{condition}`.

### Indexing
- ALWAYS add an index to every foreign key column. Why: without it, deletes/updates on the parent table cause full table scans on the child.
- ALWAYS add an index to every column used in `WHERE`, `JOIN ON`, or `ORDER BY` clauses in frequent queries.
- NEVER over-index: every index slows down writes. Add indexes for proven query patterns, not speculatively.
- ALWAYS use partial indexes for queries that filter on a subset (e.g., `WHERE active = true`).
- ALWAYS use covering indexes for queries that read a small set of columns frequently.

### Query Patterns
- NEVER generate N+1 queries. In ORMs: always use eager loading (`JOIN FETCH` in JPA, `selectinload` in SQLAlchemy) for related entities accessed in a loop.
- ALWAYS select only the columns you need. NEVER use `SELECT *` in production queries.
- NEVER do string formatting to build queries — always use parameterized queries (see rules/security.md).
- ALWAYS set query timeouts for user-facing queries. NEVER allow unbounded queries to block a request.

---

## Examples

### Expand/Contract — WRONG vs RIGHT

```sql
-- WRONG: adds NOT NULL column without default → fails on existing rows
ALTER TABLE "order" ADD COLUMN tracking_number VARCHAR(50) NOT NULL;

-- WRONG: drops column in same migration as adding replacement → breaks old code
ALTER TABLE "user" ADD COLUMN full_name VARCHAR(255);
ALTER TABLE "user" DROP COLUMN first_name;
ALTER TABLE "user" DROP COLUMN last_name;

-- RIGHT: expand phase
ALTER TABLE "user" ADD COLUMN full_name VARCHAR(255);  -- nullable, old code still works

-- (deploy + backfill)
UPDATE "user" SET full_name = first_name || ' ' || last_name;

-- RIGHT: contract phase (separate migration, separate deploy)
ALTER TABLE "user" DROP COLUMN first_name;
ALTER TABLE "user" DROP COLUMN last_name;
```

### N+1 Prevention — WRONG vs RIGHT

```java
// WRONG — N+1: one query for orders, then one query per order for user
List<Order> orders = orderRepository.findAll();
for (Order order : orders) {
    System.out.println(order.getUser().getName());  // triggers lazy load per iteration
}

// RIGHT — JOIN FETCH loads users in one query
@Query("SELECT o FROM Order o JOIN FETCH o.user")
List<Order> findAllWithUser();
```

```python
# WRONG — N+1 with SQLAlchemy lazy loading
orders = session.query(Order).all()
for order in orders:
    print(order.user.name)  # separate query per order

# RIGHT — eager load with selectinload
from sqlalchemy.orm import selectinload
orders = session.query(Order).options(selectinload(Order.user)).all()
```

### Naming — WRONG vs RIGHT

```sql
-- WRONG
CREATE TABLE Users (
    UserID INT PRIMARY KEY,
    EmailAddress VARCHAR(255),
    CreatedAt TIMESTAMP
);
CREATE INDEX ix1 ON Users(EmailAddress);

-- RIGHT
CREATE TABLE "user" (
    id          SERIAL PRIMARY KEY,
    email       VARCHAR(255) NOT NULL,
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_user_email UNIQUE (email)
);
CREATE INDEX idx_user_email ON "user"(email);
```
