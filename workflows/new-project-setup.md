# New Project Setup Workflow

Use this workflow when starting a new project from scratch with AI assistance.

## Prerequisites
- AIBestPractice repository cloned at `~/AIBestPractice` (or wherever you store it)
- bootstrap scripts are executable: `chmod +x ~/AIBestPractice/scripts/*.sh`
- Docker installed (for Testcontainers in integration tests)
- Java 21 or Python 3.11+ installed

---

## Steps

### 1. Initialize the repository
```bash
mkdir my-project && cd my-project
git init
git commit --allow-empty -m "chore: initial commit"
```

### 2. Run the project initializer
```bash
~/AIBestPractice/scripts/init-project.sh --target . --stack java-spring-boot --tool claude-code
# or
~/AIBestPractice/scripts/init-project.sh --target . --stack python-fastapi --tool cursor
```

This creates the portable core (`AGENTS.md`, `rules/`, `playbooks/`, `checklists/`, `workflows/`) and any tool adapters you selected. `init-project.sh` already calls `apply.sh`, so you do not need to run both.

### 3. Create the project skeleton

**Before writing any code**, have AI generate the project structure:

```
In plan mode: Create the directory structure and empty skeleton files for a 
[Spring Boot / FastAPI] project named [name]. Do not implement logic yet.
Apply the layer structure from templates/[stack]/AGENTS.md.
```

### 4. Write the first failing test (TDD start)

Use `playbooks/plan.md` to define the first feature, then `playbooks/tdd-loop.md` to implement it.

NEVER write implementation code before a failing test exists.

### 5. Set up CI early (before the second feature)

Add a CI workflow (GitHub Actions / GitLab CI) that:
1. Runs unit tests
2. Runs integration tests (separate job, Docker required)
3. Reports coverage
4. Fails build on coverage below threshold

Template: `.github/workflows/ci.yml` (create with AI, verify it runs).

### 6. Add `.gitignore` before any commit
```bash
# Java
curl -sL https://www.toptal.com/developers/gitignore/api/java,maven,intellij > .gitignore
# Python  
curl -sL https://www.toptal.com/developers/gitignore/api/python,pycharm,vscode > .gitignore
```

Review it and add project-specific entries.

### 7. Add `.env.example`
Create `.env.example` with all required environment variable names (no values).  
Add `.env` to `.gitignore`.

### 8. Commit the skeleton
```bash
git add .
git commit -m "chore: project skeleton with AIBestPractice rules"
```

---

## Verification
- [ ] `AGENTS.md` exists and project-specific sections are filled in
- [ ] `rules/` directory is linked or copied
- [ ] `playbooks/` directory is linked or copied
- [ ] At least one failing test exists
- [ ] `.gitignore` is present and excludes build artifacts and `.env`
- [ ] CI pipeline is configured
- [ ] Managed symlinks are healthy: `~/AIBestPractice/scripts/sync.sh --target .`
