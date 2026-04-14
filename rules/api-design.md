# rules/api-design.md
# REST API design rules. Apply to every HTTP API regardless of framework.

## Overview
Consistent API design reduces client friction and prevents the "what does this endpoint do?" category
of bug. These rules cover URL naming, versioning, HTTP semantics, pagination, and error responses.

---

## Rules

### URL Naming
- ALWAYS use lowercase kebab-case for URL path segments: `/user-profiles`, not `/UserProfiles` or `/user_profiles`.
- ALWAYS use plural nouns for resource collections: `/orders`, `/products`, `/users`.
- NEVER use verbs in URLs for CRUD operations. The HTTP method is the verb.
- ALWAYS use nested resources for relationships: `/users/{userId}/orders`, not `/getUserOrders?userId=`.
- ALWAYS use `{camelCase}` for path variable names in documentation but `snake_case` in implementation where the language convention requires it.

### HTTP Methods and Status Codes
- ALWAYS use the correct HTTP method: GET (read), POST (create), PUT (full replace), PATCH (partial update), DELETE (remove).
- ALWAYS return `201 Created` with a `Location` header after successful resource creation.
- ALWAYS return `204 No Content` for successful DELETE or actions with no response body.
- ALWAYS return `400 Bad Request` for client-side validation errors with a body describing the fields.
- ALWAYS return `404 Not Found` when a requested resource does not exist — NEVER return `200` with a null body.
- ALWAYS return `409 Conflict` when a create operation would violate a uniqueness constraint.
- NEVER use `200 OK` for errors, even partial ones.

### Versioning
- ALWAYS version APIs in the URL path: `/api/v1/users`. Why: explicit, cache-friendly, unambiguous.
- NEVER use header-based versioning for public APIs. Why: harder to test and document.
- ALWAYS maintain backwards compatibility within a major version. Adding fields is backwards compatible; removing or renaming fields is not.
- ALWAYS deprecate old versions before removing them, and communicate the timeline.

### Request and Response Bodies
- ALWAYS use JSON for request and response bodies. Set `Content-Type: application/json`.
- ALWAYS use `camelCase` for JSON field names in request/response bodies.
- ALWAYS use ISO 8601 for dates and timestamps: `2025-04-13T10:30:00Z`.
- NEVER return arrays as top-level response — wrap in an object: `{ "data": [...], "meta": {...} }`.
- ALWAYS include a `data` wrapper for single resources too, for consistency.

### Pagination
- ALWAYS paginate list endpoints that can return more than 20 items.
- ALWAYS use cursor-based pagination for large or frequently-updated datasets.
- ALWAYS use offset pagination when the client needs random access: `?page=2&pageSize=20`.
- ALWAYS include pagination metadata in the response: `total`, `page`, `pageSize`, `hasNextPage`.

### Error Responses
- ALWAYS return a consistent error response structure across all endpoints:
  ```json
  {
    "error": {
      "code": "VALIDATION_FAILED",
      "message": "Request validation failed",
      "details": [{ "field": "email", "message": "must be a valid email" }],
      "correlationId": "abc-123"
    }
  }
  ```
- ALWAYS include a `correlationId` in error responses for tracing.
- NEVER expose stack traces, internal class names, or SQL errors to clients.
- ALWAYS use machine-readable error codes (e.g., `ORDER_NOT_FOUND`) in addition to human-readable messages.

---

## Examples

### URL Design — WRONG vs RIGHT

```
# WRONG
GET  /getUser?id=5
POST /createOrder
PUT  /updateUserProfile/5
GET  /UserOrders?userId=5

# RIGHT
GET  /api/v1/users/5
POST /api/v1/orders
PUT  /api/v1/users/5/profile
GET  /api/v1/users/5/orders
```

### Status Codes — WRONG vs RIGHT

```
# WRONG
POST /api/v1/users → 200 OK { "id": 1, "name": "Alice" }
GET  /api/v1/users/999 → 200 OK { "user": null }
DELETE /api/v1/orders/5 → 200 OK { "success": true }

# RIGHT
POST /api/v1/users → 201 Created
                      Location: /api/v1/users/1
                      { "data": { "id": 1, "name": "Alice" } }

GET  /api/v1/users/999 → 404 Not Found
                          { "error": { "code": "USER_NOT_FOUND", "message": "..." } }

DELETE /api/v1/orders/5 → 204 No Content
```

### Pagination Response — WRONG vs RIGHT

```json
// WRONG — raw array, no metadata
[{ "id": 1 }, { "id": 2 }]

// RIGHT — wrapped with metadata
{
  "data": [{ "id": 1 }, { "id": 2 }],
  "meta": {
    "total": 150,
    "page": 1,
    "pageSize": 20,
    "hasNextPage": true
  }
}
```
