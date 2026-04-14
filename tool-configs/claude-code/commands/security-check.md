---
name: security-check
description: Scan for common security vulnerabilities. Usage: /security-check [path or 'all']
allowed-tools: Read, Glob, Grep, Bash
---

# /security-check — Security Vulnerability Scan

This file only carries Claude slash-command metadata.

Use `@playbooks/security-check.md` as the canonical procedure.

## Claude Adapter Notes
- Read `@AGENTS.md` first.
- Pull in `@rules/security.md` before scanning.
- Report findings by severity with a concrete remediation step.
