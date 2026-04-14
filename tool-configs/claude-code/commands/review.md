---
name: review
description: Comprehensive code review checklist. Run on any diff before committing or approving a PR.
allowed-tools: Read, Glob, Grep, Bash
---

# /review — Code Review Checklist

This file only carries Claude slash-command metadata.

Use `@playbooks/review.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Pull in `@rules/security.md` before reporting findings.
- Keep the output findings-first and cite files or line numbers whenever possible.
