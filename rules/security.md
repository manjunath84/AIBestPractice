# rules/security.md
# Security rules — OWASP Top 10, secrets management, authentication. Apply to every project.

## Overview
Security rules are non-negotiable. Every one of them comes from a real class of vulnerability.
Read these before writing any code that handles user input, credentials, or external data.

---

## Rules

### Secrets and Credentials
- NEVER hardcode secrets, API keys, passwords, or tokens in source code or config files committed to version control.
- ALWAYS read secrets from environment variables or a secrets manager (Vault, AWS Secrets Manager, GCP Secret Manager).
- NEVER log secrets, tokens, or passwords at any log level.
- ALWAYS rotate secrets immediately if they are accidentally committed. Treat exposure as a confirmed breach.
- NEVER store passwords in plaintext. ALWAYS hash with bcrypt, Argon2, or scrypt.

### Input Validation (Injection Prevention)
- ALWAYS validate and sanitize all input that crosses a trust boundary (HTTP request, message queue, file upload, CLI argument).
- NEVER construct SQL queries by string concatenation. ALWAYS use parameterized queries or an ORM.
- NEVER construct shell commands with user input. If unavoidable, use an allowlist and escape with the platform's safe API.
- NEVER use `eval()` or `exec()` on user-supplied data (Python, JavaScript).
- ALWAYS validate file upload types by MIME type and file signature — NEVER trust the `Content-Type` header alone.

### Authentication and Authorization
- ALWAYS enforce authentication at the framework/middleware level — NEVER rely on individual endpoint guards alone.
- ALWAYS verify authorization (does this user own this resource?) on every request, not just at login.
- ALWAYS use short-lived tokens (JWT exp ≤ 1 hour for access tokens; refresh tokens separately stored and rotatable).
- NEVER store JWTs in `localStorage`. Use `httpOnly` cookies for web clients.
- ALWAYS invalidate sessions on logout. NEVER rely on token expiry alone.
- ALWAYS enforce rate limiting on authentication endpoints to prevent brute force.

### Cross-Site Scripting (XSS)
- NEVER render user-controlled content as raw HTML. ALWAYS use context-aware output encoding.
- ALWAYS set `Content-Security-Policy` headers. Disallow inline scripts.
- ALWAYS set `X-Content-Type-Options: nosniff` and `X-Frame-Options: DENY`.

### Sensitive Data Exposure
- NEVER return stack traces, internal error messages, or system paths in API responses to clients.
- ALWAYS use HTTPS everywhere. Redirect HTTP to HTTPS at the infrastructure level.
- NEVER log PII (names, emails, phone numbers, IP addresses) unless required by law and documented.
- ALWAYS mask/truncate sensitive values in logs (e.g., show last 4 digits of card, `***` for passwords).

### Dependency Security
- ALWAYS run a dependency vulnerability scan (OWASP Dependency-Check, `pip-audit`, `npm audit`, Snyk) in CI.
- NEVER use a dependency with a known critical CVE. Update or replace it immediately.
- ALWAYS pin dependency versions (lock files). NEVER use `*` or unpinned ranges in production dependencies.

### Cryptography
- NEVER implement custom cryptography. Use well-audited libraries (Bouncy Castle, Python `cryptography`).
- ALWAYS use authenticated encryption (AES-GCM, ChaCha20-Poly1305). NEVER use AES-ECB.
- NEVER use MD5 or SHA-1 for security-sensitive hashing. Use SHA-256 or stronger.
- ALWAYS use a cryptographically secure random number generator (`SecureRandom` in Java, `secrets` in Python).

---

## Examples

### SQL Injection — WRONG vs RIGHT

```java
// WRONG — string concatenation
String sql = "SELECT * FROM users WHERE email = '" + email + "'";

// RIGHT — parameterized query
String sql = "SELECT * FROM users WHERE email = ?";
PreparedStatement stmt = conn.prepareStatement(sql);
stmt.setString(1, email);
```

```python
# WRONG
query = f"SELECT * FROM users WHERE email = '{email}'"
cursor.execute(query)

# RIGHT — parameterized
cursor.execute("SELECT * FROM users WHERE email = %s", (email,))
```

### Secrets — WRONG vs RIGHT

```java
// WRONG
private static final String API_KEY = "sk-abc123secret";

// RIGHT — read from environment
private final String apiKey = System.getenv("PAYMENT_API_KEY");
// or via Spring: @Value("${payment.api-key}")
```

```python
# WRONG
DATABASE_URL = "postgresql://admin:password123@localhost/mydb"

# RIGHT
import os
DATABASE_URL = os.environ["DATABASE_URL"]  # raises KeyError if missing — fail fast
```

### Error Response — WRONG vs RIGHT

```java
// WRONG — leaks internal details
catch (Exception e) {
    return ResponseEntity.status(500).body(e.toString());
}

// RIGHT — opaque error with correlation ID
catch (Exception e) {
    String correlationId = UUID.randomUUID().toString();
    log.error("Unhandled error [correlationId={}]", correlationId, e);
    return ResponseEntity.status(500)
        .body(new ErrorResponse("Internal server error", correlationId));
}
```

### Password Storage — WRONG vs RIGHT

```python
# WRONG
user.password = hashlib.md5(password.encode()).hexdigest()

# RIGHT — bcrypt with cost factor
from passlib.hash import bcrypt
user.password_hash = bcrypt.hash(password)
# verification: bcrypt.verify(password, user.password_hash)
```
