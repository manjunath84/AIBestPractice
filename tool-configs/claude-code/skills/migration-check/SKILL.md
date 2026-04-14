---
name: migration-check
description: Verify database migrations are backwards compatible and safe before applying.
paths: ["**/migration*", "**/migrations/**", "**/db/migration/**", "**/*.sql", "**/V*.sql"]
user-invocable: true
---

# Migration Check Skill

This file only carries Claude skill activation metadata.

Use `@playbooks/migration-check.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Use the skill metadata here only to decide when the playbook should be loaded.
