---
name: security-check
description: Scan for common security vulnerabilities. Usage: /security-check [path or 'all']
allowed-tools: Read, Glob, Grep, Bash
---

# /security-check — Security Vulnerability Scan

Scan `$ARGUMENTS` (or the whole project if 'all') for common security vulnerabilities.

## Steps

1. **Read @rules/security.md** before starting.

2. **Scan for secrets.**
   ```bash
   grep -r "password\s*=\s*['\"]" --include="*.java" --include="*.py"
   grep -r "api_key\s*=\s*['\"]" --include="*.java" --include="*.py"
   grep -rE "(sk-|pk-|ghp_|xoxb-)[a-zA-Z0-9]+" .
   ```
   Report any hardcoded secrets as CRITICAL.

3. **Scan for SQL injection.**
   ```bash
   grep -r "Statement\|createQuery\|execute(" --include="*.java" -A 2
   grep -r "cursor.execute\|session.execute" --include="*.py" -A 2
   ```
   Flag any query built by string concatenation or f-string formatting.

4. **Scan for unsafe deserialization / eval.**
   ```bash
   grep -r "eval(\|exec(\|pickle.loads(" --include="*.py"
   grep -r "ObjectInputStream\|readObject()" --include="*.java"
   ```

5. **Scan for missing input validation** at API entry points.
   - Java: Check that `@Valid` is present on all `@RequestBody` params in controllers.
   - Python: Check that FastAPI route handlers use Pydantic models, not plain dicts.

6. **Scan for missing authentication/authorization.**
   - Check that protected endpoints have auth annotations/dependencies.
   - Look for endpoints without `@PreAuthorize`, `@Secured` (Spring) or `Depends(get_current_user)` (FastAPI).

7. **Check dependency vulnerabilities.**
   - Java: `./mvnw dependency:check` (OWASP Dependency-Check plugin)
   - Python: `pip-audit` or `uv run pip-audit`
   Report any HIGH or CRITICAL CVEs.

8. **Report findings** formatted as:
   - `CRITICAL:` — immediate risk, must fix before any deployment
   - `HIGH:` — significant risk, fix before next release
   - `MEDIUM:` — should fix in current sprint
   - `INFO:` — awareness item, no immediate action required
