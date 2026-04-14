# rules/performance.md
# Performance rules: profile before optimizing, N+1 prevention, caching, and lazy loading.

## Overview
Premature optimization is the root of much AI-generated complexity. These rules establish when
and how to optimize: always measure first, fix the worst offender, measure again.

---

## Rules

### Profile First
- ALWAYS profile before optimizing. NEVER guess at bottlenecks.
- ALWAYS establish a baseline metric (p50/p95 latency, throughput, memory) before making a change.
- ALWAYS measure again after the change to confirm the improvement.
- NEVER optimize code that is not on the critical path. Optimize the 20% that causes 80% of the latency.

### Database Performance
- NEVER generate N+1 queries. This is the #1 avoidable performance bug in ORM-based projects.
  - Java/JPA: use `JOIN FETCH` or `@EntityGraph` for associations accessed in loops.
  - Python/SQLAlchemy: use `selectinload` or `joinedload` for related objects accessed in loops.
- ALWAYS add `EXPLAIN ANALYZE` output to any migration that adds or modifies indexes.
- ALWAYS set a query timeout for user-facing database queries. Default: 5 seconds.
- ALWAYS paginate queries that can return unbounded result sets.
- NEVER load entire tables into memory for processing. Use server-side streaming or cursor iteration.

### Caching
- ALWAYS cache at the outermost layer possible (HTTP response caching before application caching).
- ALWAYS define cache TTL explicitly. NEVER use infinite TTL for mutable data.
- ALWAYS handle cache misses gracefully — the system must function correctly without the cache.
- ALWAYS invalidate cache on write. Stale reads are acceptable; stale writes (serving outdated data after an update) are often not.
- NEVER cache non-idempotent operation results.
- ALWAYS use a distributed cache (Redis) in multi-instance deployments. In-memory caches do not share state across instances.

### Lazy Loading
- ALWAYS use lazy loading for expensive resources that are not always needed.
- NEVER eagerly load associated entities that are only needed in some code paths.
- ALWAYS be explicit about fetch strategy: LAZY vs EAGER. NEVER rely on ORM defaults silently.
  - JPA default: `@OneToMany` is LAZY (good), `@ManyToOne` is EAGER (often bad — override to LAZY).

### Resource Management
- ALWAYS close resources (connections, streams, files) in `finally` blocks or try-with-resources.
- ALWAYS use connection pooling for database connections. NEVER open a new connection per request.
- ALWAYS configure connection pool size explicitly based on DB server limits. NEVER use defaults in production.
- ALWAYS use async I/O for high-throughput services. NEVER block threads on I/O in async runtimes.

---

## Examples

### N+1 — WRONG vs RIGHT

```java
// WRONG — N+1: 1 query for orders + N queries for users
List<Order> orders = orderRepo.findAll();
orders.forEach(o -> System.out.println(o.getUser().getName())); // triggers lazy load per order

// RIGHT — single join query
@Query("SELECT o FROM Order o JOIN FETCH o.user WHERE o.status = :status")
List<Order> findByStatusWithUser(@Param("status") OrderStatus status);
```

```python
# WRONG — N+1 with SQLAlchemy
orders = session.scalars(select(Order)).all()
for order in orders:
    print(order.user.name)  # lazy load per row → N queries

# RIGHT — eager load in one query
from sqlalchemy.orm import selectinload
orders = session.scalars(
    select(Order).options(selectinload(Order.user))
).all()
```

### Cache with TTL and Invalidation — WRONG vs RIGHT

```java
// WRONG — infinite cache with no invalidation
@Cacheable("users")  // no TTL, no eviction on update
public User getUser(Long id) { ... }

// RIGHT — TTL defined, eviction on write
@Cacheable(value = "users", key = "#id")
public User getUser(Long id) { ... }

@CacheEvict(value = "users", key = "#user.id")
public User updateUser(User user) { ... }
// Also configure TTL in CacheManager: 5 minutes
```

### Unbounded Query — WRONG vs RIGHT

```python
# WRONG — loads entire table
def get_all_orders() -> list[Order]:
    return db.query(Order).all()  # could be 10 million rows

# RIGHT — paginated
def get_orders(page: int = 1, page_size: int = 20) -> Page[Order]:
    offset = (page - 1) * page_size
    items = db.query(Order).offset(offset).limit(page_size).all()
    total = db.query(func.count(Order.id)).scalar()
    return Page(items=items, total=total, page=page, page_size=page_size)
```

### JPA Fetch Strategy — WRONG vs RIGHT

```java
// WRONG — EAGER default on @ManyToOne loads user on every order query
@Entity
public class Order {
    @ManyToOne  // defaults to EAGER — user loaded even when not needed
    private User user;
}

// RIGHT — explicit LAZY, load when needed
@Entity
public class Order {
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;
}
```
