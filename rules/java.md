# rules/java.md
# Java 21+ coding rules. These rules MUST be followed for all Java code in any project.

## Overview
All Java code targets Java 21+. Use modern language features — records, sealed types, pattern matching,
SequencedCollection, virtual threads — wherever they reduce boilerplate and increase clarity.

---

## Rules

### Language Features
- ALWAYS use `record` for immutable data carriers instead of POJO + Lombok. Why: records give you equals/hashCode/toString for free and signal immutability clearly.
- ALWAYS use sealed interfaces/classes for closed type hierarchies (e.g., domain events, result types). Why: the compiler enforces exhaustiveness in switch expressions.
- ALWAYS use pattern matching in switch expressions instead of `instanceof` chains. Why: more readable and exhaustive.
- ALWAYS use text blocks for multiline strings (SQL, JSON, HTML). Why: eliminates escape noise.
- NEVER use raw types. ALWAYS parameterize generics.
- NEVER use `var` for fields or method return types — only for local variables where the type is obvious from the right-hand side.

### Null Safety
- NEVER return `null` from a public method. Return `Optional<T>` for absent values.
- NEVER call `Optional.get()` without first calling `isPresent()` or using `orElseThrow()`.
- ALWAYS use `Optional.orElseThrow(SpecificException::new)` — never `Optional.get()`.
- ALWAYS annotate method parameters with `@NonNull` / `@Nullable` (or equivalent) at service/API boundaries.

### Collections
- ALWAYS use `List.of()`, `Set.of()`, `Map.of()` for immutable collections. Why: prevents accidental mutation.
- NEVER modify a collection returned from a repository or service; copy it first if mutation is needed.
- ALWAYS prefer `SequencedCollection` / `SequencedMap` type when order matters (Java 21+).

### Stream API
- ALWAYS use `Stream` for transforming collections. NEVER use for-loops to build result lists.
- NEVER use streams with side effects (e.g., `forEach` that mutates external state). Use `collect` instead.
- ALWAYS terminate streams; NEVER store an unconsumed `Stream` in a field or return it from a method.

### Concurrency
- ALWAYS use virtual threads (`Thread.ofVirtual()` or `Executors.newVirtualThreadPerTaskExecutor()`) for I/O-bound tasks in Java 21+. Why: eliminates thread pool sizing guesswork.
- NEVER use raw `synchronized` for new code; use `ReentrantLock`, `Semaphore`, or structured concurrency.
- ALWAYS use `CompletableFuture` for async composition; NEVER block with `.get()` inside async chains.

### Logging
- ALWAYS use SLF4J (`LoggerFactory.getLogger(ClassName.class)`). NEVER use `System.out.println`.
- ALWAYS use parameterized logging: `log.info("User {} logged in", userId)`. NEVER use string concatenation.
- NEVER log sensitive data (passwords, tokens, PII) at any level.
- ALWAYS log at `WARN` or `ERROR` when catching exceptions; include the exception as the last argument.

### Imports and Dependencies
- NEVER use `import static` for anything other than test assertions and constants.
- ALWAYS use constructor injection in Spring components. NEVER use field injection (`@Autowired` on fields).

---

## Examples

### Record vs POJO — WRONG vs RIGHT

```java
// WRONG — verbose POJO
public class UserDto {
    private String name;
    private String email;
    // getters, setters, equals, hashCode, toString — 50 lines of noise
}

// RIGHT — Java 21 record
public record UserDto(String name, String email) {}
```

### Sealed Types + Pattern Matching — WRONG vs RIGHT

```java
// WRONG — instanceof chain, no exhaustiveness check
if (event instanceof OrderPlaced) { ... }
else if (event instanceof OrderCancelled) { ... }
// silent: new event subtypes silently fall through

// RIGHT — sealed interface + switch expression
public sealed interface OrderEvent permits OrderPlaced, OrderCancelled, OrderShipped {}

String describe(OrderEvent event) {
    return switch (event) {
        case OrderPlaced p    -> "Placed order " + p.orderId();
        case OrderCancelled c -> "Cancelled: " + c.reason();
        case OrderShipped s   -> "Shipped via " + s.carrier();
        // compiler error if a new permit is added and not handled
    };
}
```

### Optional — WRONG vs RIGHT

```java
// WRONG
User user = userRepository.findById(id);  // returns null
if (user != null) { ... }

// ALSO WRONG
Optional<User> opt = userRepository.findById(id);
return opt.get();  // throws if empty

// RIGHT
User user = userRepository.findById(id)
    .orElseThrow(() -> new UserNotFoundException("User not found: " + id));
```

### Logging — WRONG vs RIGHT

```java
// WRONG
System.out.println("Processing order: " + orderId);
log.error("Failed: " + e.getMessage());

// RIGHT
log.info("Processing order: {}", orderId);
log.error("Failed to process order {}: {}", orderId, e.getMessage(), e);
```

### Streams — WRONG vs RIGHT

```java
// WRONG — imperative accumulation
List<String> names = new ArrayList<>();
for (User user : users) {
    if (user.isActive()) {
        names.add(user.getName().toUpperCase());
    }
}

// RIGHT
List<String> names = users.stream()
    .filter(User::isActive)
    .map(User::getName)
    .map(String::toUpperCase)
    .toList();  // Java 16+: immutable list directly
```

### Text Blocks — WRONG vs RIGHT

```java
// WRONG
String sql = "SELECT u.id, u.name\n" +
             "FROM users u\n" +
             "WHERE u.active = true\n" +
             "ORDER BY u.name";

// RIGHT
String sql = """
        SELECT u.id, u.name
        FROM users u
        WHERE u.active = true
        ORDER BY u.name
        """;
```
