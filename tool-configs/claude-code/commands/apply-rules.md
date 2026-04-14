---
name: apply-rules
description: Apply AIBestPractice rules to an existing project. Usage: /apply-rules [project-path]
allowed-tools: Read, Glob, Grep, Bash, Write
---

# /apply-rules — Apply AIBestPractice to a Project

Apply AIBestPractice to an existing project at `$ARGUMENTS` (or the current directory).

## Steps

1. **Detect the project stack.**
2. **Check for existing context files.**
   - `AGENTS.md`
   - `CLAUDE.md`
   - `.cursorrules`
   - `.claude/settings.json`
3. **Run the apply script.**
   ```bash
   ./scripts/apply.sh --target "${1:-.}" --stack "[detected stack]" --tool all
   ```
4. **Review the emitted files.**
5. **Update `AGENTS.md`** with project-specific context.
6. **Review `lessons/lessons.md`** for the most relevant past mistakes.
7. **Report** files created, gaps found, and the next verification step.
