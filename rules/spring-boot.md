# rules/spring-boot.md
# Spring Boot rules. Apply in addition to rules/java.md for all Spring Boot projects.

## Overview
These rules govern Spring Boot-specific patterns: dependency injection, validation, configuration,
profiles, security, and actuator. Read rules/java.md first.

---

## Rules

### Dependency Injection
- ALWAYS use constructor injection. NEVER use field injection (`@Autowired` on fields). Why: constructor injection makes dependencies explicit, enables immutability, and makes unit testing without the Spring context possible.
- ALWAYS declare injected dependencies as `final` fields.
- NEVER use `@Autowired` on constructors when there is only one constructor — Spring injects automatically.
- NEVER use `@Autowired` on setter methods for required dependencies.

### Validation
- ALWAYS annotate request DTOs with Bean Validation constraints (`@NotNull`, `@NotBlank`, `@Size`, `@Email`, etc.).
- ALWAYS annotate controller method parameters or request bodies with `@Valid` to trigger validation. Without `@Valid`, annotations on the DTO are silently ignored.
- ALWAYS return a structured `400 Bad Request` response with field-level error details when validation fails — use `@ControllerAdvice` + `MethodArgumentNotValidException` handler.
- NEVER validate business rules in controllers. Controllers validate input format; services validate business rules.

### Configuration
- ALWAYS use `@ConfigurationProperties` with a typed Java record or class for groups of related config values.
- NEVER inject individual `@Value` strings for more than 2 related config values — group them.
- ALWAYS validate configuration on startup with `@Validated` on `@ConfigurationProperties` classes.
- ALWAYS use Spring profiles (`application-dev.yml`, `application-prod.yml`) for environment-specific config.
- NEVER put secrets in `application.yml`. Use environment variable substitution: `password: ${DB_PASSWORD}`.

### Controllers
- ALWAYS use `@RestController` for API controllers. NEVER use `@Controller` + `@ResponseBody` on every method.
- ALWAYS return `ResponseEntity<T>` for endpoints that need non-200 status codes. Use `@ResponseStatus` only for uniform status across all responses.
- ALWAYS use `@PathVariable`, `@RequestParam`, and `@RequestBody` explicitly. NEVER use `HttpServletRequest` directly to parse parameters.
- NEVER put business logic in controllers. Controllers orchestrate; services decide.

### Exception Handling
- ALWAYS centralize exception handling in a `@ControllerAdvice` class. NEVER scatter try/catch blocks across controllers.
- ALWAYS map domain exceptions to appropriate HTTP status codes in the `@ControllerAdvice`.
- ALWAYS return a consistent error response body structure (e.g., `{ "error": "...", "code": "...", "correlationId": "..." }`).

### Actuator and Observability
- ALWAYS expose `/actuator/health` and `/actuator/info`. Restrict other endpoints to internal networks.
- ALWAYS configure custom health indicators for critical external dependencies (database, message broker, external APIs).
- ALWAYS use Spring's `Micrometer` for metrics. NEVER use ad hoc counters.

---

## Examples

### Constructor Injection — WRONG vs RIGHT

```java
// WRONG — field injection, cannot unit-test without Spring context
@Service
public class OrderService {
    @Autowired
    private OrderRepository orderRepository;
    @Autowired
    private EmailService emailService;
}

// RIGHT — constructor injection, final fields, testable without Spring
@Service
public class OrderService {
    private final OrderRepository orderRepository;
    private final EmailService emailService;

    public OrderService(OrderRepository orderRepository, EmailService emailService) {
        this.orderRepository = orderRepository;
        this.emailService = emailService;
    }
}
```

### Validation — WRONG vs RIGHT

```java
// WRONG — @Valid missing; validation annotations are silently ignored
@PostMapping("/orders")
public ResponseEntity<OrderResponse> create(@RequestBody CreateOrderRequest request) {
    // request.productId could be null, no validation ran
    return ResponseEntity.ok(orderService.create(request));
}

// RIGHT — @Valid triggers Bean Validation
@PostMapping("/orders")
public ResponseEntity<OrderResponse> create(@Valid @RequestBody CreateOrderRequest request) {
    return ResponseEntity.status(HttpStatus.CREATED).body(orderService.create(request));
}

// DTO
public record CreateOrderRequest(
    @NotNull Long productId,
    @Min(1) @Max(100) int quantity
) {}
```

### ConfigurationProperties — WRONG vs RIGHT

```java
// WRONG — scattered @Value for related config
@Value("${payment.url}") private String paymentUrl;
@Value("${payment.timeout}") private int timeout;
@Value("${payment.api-key}") private String apiKey;

// RIGHT — grouped, validated, immutable
@ConfigurationProperties(prefix = "payment")
@Validated
public record PaymentProperties(
    @NotBlank String url,
    @Positive Duration timeout,
    @NotBlank String apiKey
) {}
```

### ControllerAdvice — WRONG vs RIGHT

```java
// WRONG — try/catch scattered in every controller
@PostMapping("/users")
public ResponseEntity<?> create(@RequestBody UserRequest req) {
    try {
        return ResponseEntity.ok(userService.create(req));
    } catch (UserAlreadyExistsException e) {
        return ResponseEntity.status(409).body(e.getMessage());
    }
}

// RIGHT — centralized handler
@RestControllerAdvice
public class GlobalExceptionHandler {
    @ExceptionHandler(UserAlreadyExistsException.class)
    @ResponseStatus(HttpStatus.CONFLICT)
    public ErrorResponse handleDuplicate(UserAlreadyExistsException e) {
        return new ErrorResponse("USER_EXISTS", e.getMessage());
    }
}
```
