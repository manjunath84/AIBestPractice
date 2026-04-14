---
name: apply-rules
description: Apply AIBestPractice rules to an existing project. Usage: /apply-rules [project-path]
allowed-tools: Read, Glob, Grep, Bash, Write
---

# /apply-rules — Apply AIBestPractice to a Project

This file only carries Claude slash-command metadata.

Use `@playbooks/apply-rules.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Detect the stack before emitting files.
- Pick one explicit tool set unless the user asked for every adapter.
- Report conflicts instead of silently replacing local project files.
