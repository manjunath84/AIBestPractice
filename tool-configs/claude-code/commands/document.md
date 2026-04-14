---
name: document
description: Generate documentation following project standards. Usage: /document path/to/file [type]
allowed-tools: Read, Glob, Grep, Write, Bash
---

# /document — Generate Documentation

Generate documentation for `$ARGUMENTS` following `@rules/documentation.md`.

## Steps

1. Determine the documentation type.
2. Read the existing documentation.
3. Update only the relevant section.
4. Verify commands and examples if they are part of the output.
5. Re-read the generated documentation and remove empty wording.
