# AI Anti-Patterns

Common patterns that AI coding assistants generate that look correct but are subtly wrong.
Study these before accepting AI-generated code.

---

## Java Anti-Patterns

### 1. `Optional.get()` Without Guard
```java
// AI generates this frequently — looks fine, crashes on empty
Optional<User> user = repo.findById(id);
return user.get().getName();  // NoSuchElementException when empty

// Correct
return repo.findById(id)
    .orElseThrow(() -> new UserNotFoundException(id))
    .getName();
```

### 2. Field Injection
```java
// AI defaults to this — cannot unit-test without Spring context
@Service
public class OrderService {
    @Autowired private OrderRepository repo;  // anti-pattern
}

// Correct
@Service
public class OrderService {
    private final OrderRepository repo;
    public OrderService(OrderRepository repo) { this.repo = repo; }
}
```

### 3. Missing `@Valid`
```java
// AI generates the annotation on the DTO but forgets @Valid on the method
@PostMapping("/orders")
public ResponseEntity<?> create(@RequestBody CreateOrderRequest req) {  // @Valid missing!
    // validation silently skipped — invalid data enters service
}
```

### 4. `SELECT *` in JPA Queries
```java
// AI writes this — loads all columns including BLOBs
@Query("SELECT u FROM User u")
List<User> findAll();

// Correct — project to DTO
@Query("SELECT new com.example.UserSummary(u.id, u.name) FROM User u")
List<UserSummary> findAllSummaries();
```

### 5. N+1 Queries in Loops
```java
// AI generates this — triggers one query per iteration
List<Order> orders = orderRepo.findAll();
orders.forEach(o -> process(o.getUser().getName()));  // N lazy loads

// Correct
@Query("SELECT o FROM Order o JOIN FETCH o.user")
List<Order> findAllWithUser();
```

### 6. Swallowed Exceptions
```java
// AI writes this when "handling" exceptions — silent failure
try {
    result = externalService.call();
} catch (Exception e) {
    // nothing — original exception lost, wrong state continues
}
```

### 7. `instanceof` Chain Instead of Sealed + Pattern Match
```java
// AI still generates this — not exhaustive, new types silently fall through
if (event instanceof OrderPlaced) { ... }
else if (event instanceof OrderCancelled) { ... }
// new event type → silent no-op

// Correct — sealed + switch
return switch (event) {
    case OrderPlaced p -> ...;
    case OrderCancelled c -> ...;
    // compiler error if new subtype not handled
};
```

---

## Python Anti-Patterns

### 8. Missing Type Hints
```python
# AI omits types in "simple" functions — type errors caught at runtime
def get_discount(order, percentage):
    return order.total * percentage

# Correct
def get_discount(order: Order, percentage: float) -> Decimal:
    return order.total * Decimal(str(percentage))
```

### 9. `Any` Type for User Input
```python
# AI uses Any when "not sure" — bypasses all type checking
def process(data: Any) -> Any:
    return data["field"]  # dict? Pydantic model? crashes at runtime

# Correct
def process(data: CreateOrderRequest) -> OrderResponse:
    return OrderResponse(order_id=data.product_id)
```

### 10. Reusing Pydantic Models Across Layers
```python
# AI uses the same model for request, response, and DB — password in response!
class User(BaseModel):
    id: int | None = None
    name: str
    password_hash: str  # accidentally included in response

@router.get("/users/{id}", response_model=User)
async def get_user(id: int) -> User: ...  # leaks password_hash!

# Correct — separate models per layer
class UserCreate(BaseModel): ...     # request (has password field)
class UserResponse(BaseModel): ...   # response (no password, has id)
class UserDB(Base): ...              # SQLAlchemy ORM model
```

### 11. Blocking I/O in Async Handler
```python
# AI mixes sync blocking calls in async handlers — blocks the event loop
@router.get("/users/{id}")
async def get_user(id: int):
    time.sleep(1)  # blocks entire event loop
    result = requests.get("http://external.api")  # blocking HTTP in async context

# Correct
import asyncio, httpx
async def get_user(id: int):
    await asyncio.sleep(1)
    async with httpx.AsyncClient() as client:
        result = await client.get("http://external.api")
```

### 12. Bare `except:`
```python
# AI generates bare except to "be safe" — catches KeyboardInterrupt, SystemExit
try:
    result = risky_operation()
except:  # catches everything including interpreter signals
    return None  # swallows real errors

# Correct
try:
    result = risky_operation()
except SpecificError as e:
    logger.error("Operation failed: %s", e)
    raise ServiceError("Could not complete operation") from e
```

---

## Architecture Anti-Patterns

### 13. Business Logic in Controllers/Routes
```java
// AI puts logic in controllers when asked to "add a feature"
@PostMapping("/orders")
public ResponseEntity<OrderResponse> create(@Valid @RequestBody CreateOrderRequest req) {
    if (req.quantity() > inventory.getStock(req.productId())) {
        return ResponseEntity.status(409).body(...);  // business logic here!
    }
    // ... more logic
}
// Controller should only: parse request, call service, map response
```

### 14. Creating New Utilities Instead of Searching First
```python
# AI generates new StringHelper, DateUtils, ValidationUtils
# when Apache Commons, Guava, or existing project utils already have these

# Before creating any utility, ALWAYS run:
# grep -r "def format_date\|def truncate\|def validate_email" src/
# to confirm it doesn't already exist
```

### 15. Deep Mock Chains in Unit Tests
```java
// AI mocks chains 5 levels deep — tests pass even when real impl breaks
when(orderService.getOrder(id)).thenReturn(mockOrder);
when(mockOrder.getUser()).thenReturn(mockUser);
when(mockUser.getAddress()).thenReturn(mockAddress);
when(mockAddress.getCity()).thenReturn("London");

// If any real chain breaks, all these tests still pass
// Fix: test the actual behavior with a real collaborator or write an integration test
```

---

## Detection Commands

Run these scans on any AI-generated code:

```bash
# Java: find Optional.get() usage
grep -rn "\.get()" --include="*.java" | grep -v "//\|test\|Test"

# Java: find field injection
grep -rn "@Autowired" --include="*.java" | grep -v "constructor\|//\|test"

# Java: find missing @Valid
grep -B3 "@RequestBody" --include="*.java" -rn | grep -v "@Valid"

# Python: find bare except
grep -rn "except:" --include="*.py"

# Python: find missing return type hints
grep -rn "def " --include="*.py" | grep -v " -> "

# Python: find Any usage
grep -rn ": Any\|-> Any" --include="*.py"
```
