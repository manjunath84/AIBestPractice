# Security Check Playbook

Use this playbook for code that handles user input, credentials, authorization, or database access.

## Relevant References
- `rules/security.md`

## Steps
1. Read the security rules first.
2. Scan for hardcoded secrets.
3. Scan for unsafe SQL construction.
4. Scan for unsafe code execution or deserialization.
5. Check validation at API boundaries.
6. Check authorization on protected endpoints.
7. Check dependency vulnerabilities with the ecosystem tool in use.
8. Report findings by severity.

## Report Levels
- `CRITICAL` — immediate risk, fix before deployment
- `HIGH` — significant risk, fix before next release
- `MEDIUM` — fix in the current sprint
- `INFO` — awareness item
