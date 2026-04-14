---
name: document
description: Generate documentation following project standards. Usage: /document path/to/file [type]
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /document — Generate Documentation

This file only carries Claude slash-command metadata.

Use `@playbooks/document.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Use `@rules/documentation.md` alongside the playbook.
- Keep the output scoped to the files named in `$ARGUMENTS`.
