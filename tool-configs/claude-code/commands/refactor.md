---
name: refactor
description: Safe refactoring with test coverage verification. Usage: /refactor path/to/file [goal]
allowed-tools: Read, Glob, Grep, Edit, Bash
---

# /refactor — Safe Refactoring

This file only carries Claude slash-command metadata.

Use `@playbooks/refactor.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Pull in the language-specific rule files before editing.
- Keep the response focused on behavior-preserving changes and verification.
