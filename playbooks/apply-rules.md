# Apply Rules Playbook

Use this playbook when introducing AIBestPractice into an existing project.

## Steps
1. Detect the stack from build files and application entry points.
2. Check for existing context files:
   - `AGENTS.md`
   - `CLAUDE.md`
   - `.cursorrules`
   - `.claude/settings.json`
3. Run:
   ```bash
   ./scripts/apply.sh --target /path/to/project --stack [detected stack] --tool all
   ```
4. Review what was emitted:
   - canonical files such as `AGENTS.md`, `rules/`, `playbooks/`
   - selected adapter files
5. Update the project overview, build commands, and test commands in `AGENTS.md`.
6. Review `lessons/lessons.md` for the most relevant past mistakes.
7. Report:
   - files linked or created
   - gaps that still need manual work
   - the next recommended verification step
