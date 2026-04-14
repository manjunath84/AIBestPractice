---
name: dependency-audit
description: Check for vulnerable and outdated dependencies. Run before any release.
paths: ["**/pom.xml", "**/build.gradle", "**/pyproject.toml", "**/requirements*.txt", "**/package.json"]
user-invocable: true
---

# Dependency Audit Skill

Check all dependencies for known CVEs and outdated versions.

## When This Skill Activates
- A dependency manifest is modified.
- Before creating a release branch.

## Steps
1. Run the vulnerability audit tool for the ecosystem in use.
2. Check for outdated dependencies and plugins.
3. Separate exploitable vulnerabilities from routine upgrade work.
4. Upgrade the smallest safe set first.
5. Run tests after every change.
