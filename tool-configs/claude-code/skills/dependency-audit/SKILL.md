---
name: dependency-audit
description: Check for vulnerable and outdated dependencies. Run before any release.
paths: ["**/pom.xml", "**/build.gradle", "**/pyproject.toml", "**/requirements*.txt", "**/package.json"]
user-invocable: true
---

# Dependency Audit Skill

This file only carries Claude skill activation metadata.

Use `@playbooks/dependency-audit.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Use the skill metadata here only to decide when the playbook should be loaded.
