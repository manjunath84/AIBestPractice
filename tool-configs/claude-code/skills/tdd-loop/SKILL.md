---
name: tdd-loop
description: TDD workflow — write failing test, implement to pass, refactor. Activated when writing new business logic.
paths: ["**/*Service*", "**/*service*", "**/*Controller*", "**/*router*", "**/*repository*"]
user-invocable: true
---

# TDD Loop Skill

This file only carries Claude skill activation metadata.

Use `@playbooks/tdd-loop.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Use the skill metadata here only to decide when the playbook should be loaded.
