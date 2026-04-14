---
name: dependency-audit
description: Check for vulnerable and outdated dependencies. Run before any release.
paths: ["**/pom.xml", "**/build.gradle", "**/pyproject.toml", "**/requirements*.txt", "**/package.json"]
user-invocable: true
---

# Dependency Audit Skill

Check all dependencies for known CVEs and outdated versions.

## When This Skill Activates
- A `pom.xml`, `pyproject.toml`, `requirements.txt`, or `package.json` is modified.
- Before creating a release branch.

## Steps

### Java (Maven)

```bash
# OWASP Dependency-Check (add plugin to pom.xml if not present)
./mvnw org.owasp:dependency-check-maven:check

# Check for outdated dependencies
./mvnw versions:display-dependency-updates

# Check for outdated plugins
./mvnw versions:display-plugin-updates
```

**Report threshold:**
- CRITICAL (CVSS ≥ 9.0): Must fix before any deployment. BLOCKER.
- HIGH (CVSS 7.0–8.9): Fix before next release. HIGH.
- MEDIUM (CVSS 4.0–6.9): Fix in current sprint. MEDIUM.

### Python (uv/pip)

```bash
# Vulnerability audit
uv run pip-audit
# or
pip-audit

# Outdated packages
uv pip list --outdated
# or
pip list --outdated
```

### Node.js

```bash
npm audit --audit-level=moderate
npm outdated
```

## What to Do With Findings

**CVE found:**
1. Check if your code uses the vulnerable code path (not all CVEs are exploitable in every usage).
2. Check if a patched version exists: look up the CVE on nvd.nist.gov.
3. Update the dependency: `./mvnw versions:use-latest-releases -Dincludes=groupId:artifactId`.
4. Run all tests after upgrading.
5. If no patched version exists, look for an alternative library and document the decision in an ADR.

**Outdated (no CVE):**
- Update minor/patch versions freely (they should be backwards compatible per semver).
- Update major versions with a dedicated PR, review the changelog/migration guide first.
- NEVER update all dependencies in one bulk PR — impossible to debug regressions.

## Report Format
```
## Dependency Audit Report — [date]

### Critical CVEs (must fix immediately)
- [package]@[version]: CVE-XXXX-XXXX — [description] — Fix: upgrade to [version]

### High CVEs (fix before next release)
- [package]@[version]: CVE-XXXX-XXXX — [description]

### Outdated (no known CVE)
- [package]: [current] → [latest available]

### Clean
- No issues found in [N] packages
```
