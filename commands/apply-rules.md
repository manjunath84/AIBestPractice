---
name: apply-rules
description: Apply AIBestPractice rules to an existing project. Usage: /apply-rules [project-path]
allowed-tools: Read, Glob, Grep, Bash, Write
---

# /apply-rules — Apply AIBestPractice to a Project

Apply the AIBestPractice rule set to an existing project at `$ARGUMENTS` (or current directory).

## Steps

1. **Detect the project stack.**
   - Look for: `pom.xml` / `build.gradle` → Java/Spring Boot
   - Look for: `pyproject.toml` / `requirements.txt` → Python
   - Look for: `@SpringBootApplication` class → Spring Boot
   - Look for: `FastAPI()` instantiation → FastAPI

2. **Check for existing context files.**
   - Does `CLAUDE.md` exist? If yes, read it and note what's already documented.
   - Does `AGENTS.md` exist?
   - Does `.claude/settings.json` exist?

3. **Run the apply script.**
   ```bash
   AIBP_DIR="$(dirname $(realpath $0))/.."  # or hardcoded path
   TARGET="${1:-.}"
   STACK="[detected stack]"
   $AIBP_DIR/scripts/apply.sh --target "$TARGET" --stack "$STACK"
   ```

4. **Gap analysis.** Compare what the apply script linked against the project's actual needs:
   - Are there database migrations? → Link `rules/database.md`
   - Is there an API? → Link `rules/api-design.md`
   - Are there existing tests? What framework? Confirm they match the rule files.

5. **Update or create CLAUDE.md.** Fill in the WHAT/WHY/HOW template at `templates/CLAUDE.md.template`:
   - WHAT: Detect and fill the tech stack from `pom.xml`, `pyproject.toml`, or existing README.
   - WHY: Ask the user or extract from existing README.
   - HOW: Extract actual build/test commands from `package.json`, `pom.xml`, `Makefile`, or README.

6. **Review lessons/lessons.md.** Present the top 5 most relevant past mistakes for this stack and ask the user if any have already been encountered in this project.

7. **Report.** List:
   - Files linked/created
   - Existing CLAUDE.md sections updated
   - Gaps found (rules that could not be automatically applied)
   - Recommended next step (usually: run `/review` on the largest service file)
