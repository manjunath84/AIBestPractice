---
name: test
description: Generate tests for a file or feature following project conventions. Usage: /test path/to/file
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /test — Generate Tests

This file only carries Claude slash-command metadata.

Use `@playbooks/test.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Pull in `@rules/testing-unit.md` and `@rules/testing-general.md`.
- Keep the response explicit about which tests were added, run, and still missing.
