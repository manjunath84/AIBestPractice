---
name: security-check
description: Scan for common security vulnerabilities. Usage: /security-check [path or 'all']
allowed-tools: Read, Glob, Grep, Bash
---

# /security-check — Security Vulnerability Scan

Scan `$ARGUMENTS` (or the whole project) for common security problems.

## Steps

1. **Read `@rules/security.md`.**
2. **Scan for secrets.**
3. **Scan for SQL injection.**
4. **Scan for unsafe execution or deserialization.**
5. **Check input validation at API boundaries.**
6. **Check authentication and authorization coverage.**
7. **Check dependency vulnerabilities.**
8. **Report findings** by severity.
