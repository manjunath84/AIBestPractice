---
name: document
description: Generate documentation following project standards. Usage: /document path/to/file [type]
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /document — Generate Documentation

Generate documentation for `$ARGUMENTS` following the rules in @rules/documentation.md.

## Steps

1. **Read @rules/documentation.md** before starting.

2. **Determine documentation type** from $ARGUMENTS or ask:
   - `api` — OpenAPI/Swagger annotations for a REST endpoint
   - `method` — Javadoc/docstring for a public method at a library boundary
   - `adr` — Architecture Decision Record for a significant decision
   - `readme` — README update for a new feature or changed setup step

3. **For `api` documentation:**
   - Read the controller/router file.
   - Add OpenAPI annotations (Spring: `@Operation`, `@ApiResponse`; FastAPI: already generated from Pydantic models).
   - Document every response code (200, 201, 400, 404, 409, 500).
   - Add request/response examples.
   - NEVER document what the code already makes obvious.

4. **For `method` documentation:**
   - Only document public methods at module/library boundaries.
   - Write: what it does (contract), parameters (type + meaning), return value, exceptions thrown.
   - NEVER document private methods or getters/setters.

5. **For `adr` documentation:**
   - Find the next ADR number: `ls docs/adr/ | sort | tail -1`
   - Create `docs/adr/NNN-[decision-slug].md` using the ADR template:
     ```
     # ADR-NNN: [Title]
     ## Status: Proposed / Accepted / Superseded by ADR-XXX
     ## Context: [Why did this decision need to be made?]
     ## Decision: [What was decided?]
     ## Consequences: [positive and negative outcomes]
     ```

6. **For `readme` documentation:**
   - Read the existing README.
   - Update only the relevant section (Prerequisites, Build, Test, Deploy).
   - Verify all commands work: run each build/test command and confirm output.
   - NEVER add tutorials or full API docs to the README — link to Swagger/docs instead.

7. **Verify.** Re-read the generated documentation. If any sentence can be deleted without losing information, delete it.
