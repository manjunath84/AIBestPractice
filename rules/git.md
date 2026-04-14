# rules/git.md
# Git workflow rules: commits, branches, PRs, and code review etiquette.

## Overview
Consistent git hygiene enables fast code review, clean bisect/revert, and readable history.
These rules apply to every project.

---

## Rules

### Commits
- ALWAYS use Conventional Commits format: `<type>(<scope>): <description>`.
- Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `perf`, `ci`, `build`.
- ALWAYS write commit descriptions in imperative present tense: "add user endpoint" not "added user endpoint".
- NEVER commit more than one logical change per commit. One commit = one reason to change.
- NEVER commit generated files, compiled artifacts, or lock files you didn't intentionally update.
- NEVER include "Generated with Claude Code" or similar attribution in commit messages.
- ALWAYS include the issue/ticket number in the scope when one exists: `feat(PROJ-123): add order endpoint`.

### Branches
- ALWAYS create feature branches from the main/trunk branch. NEVER work directly on `main` or `master`.
- ALWAYS use the format `<type>/<ticket-or-description>`: `feat/PROJ-123-user-auth`, `fix/login-race-condition`.
- NEVER let a branch live longer than 2 days without merging or rebasing onto main. Long-lived branches cause painful merge conflicts.
- ALWAYS delete feature branches after merging.

### Pull Requests
- ALWAYS keep PRs under 400 lines changed (excluding generated files and migrations). Why: reviewers stop reviewing above that threshold — they start rubber-stamping.
- ALWAYS include a PR description explaining *what* changed and *why*, not a list of commits.
- ALWAYS self-review your diff before requesting review. Never submit a PR you haven't read yourself.
- ALWAYS link the PR to its ticket/issue.
- NEVER force-push to a branch with an open PR that others have reviewed. Create a new commit.
- ALWAYS request exactly the reviewers who need to approve — not the whole team.

### Merging
- ALWAYS prefer squash merge for feature branches to keep main history linear and readable.
- ALWAYS rebase feature branches onto main before merging (not `--no-ff` merge commits for single-author branches).
- NEVER merge a PR with failing CI checks.
- NEVER merge your own PR without at least one approval (except documentation fixes and dependency bumps).

### What NOT to Commit
- NEVER commit `.env` files, credentials, or secrets.
- NEVER commit `*.class`, `*.pyc`, `__pycache__`, `target/`, `build/`, `dist/` directories.
- NEVER commit IDE-specific files (`.idea/`, `.vscode/`) unless the project explicitly uses shared IDE settings.
- ALWAYS add a comprehensive `.gitignore` before the first commit.

---

## Examples

### Commit Format — WRONG vs RIGHT

```
# WRONG
fixed stuff
WIP
changes
Updated UserController.java and added tests and fixed the email validation bug

# RIGHT
fix(auth): reject expired JWT tokens before processing request
feat(orders): add pagination to GET /api/v1/orders endpoint
test(user): add integration tests for duplicate email registration
refactor(payment): extract retry logic into RetryPolicy class
```

### PR Size — WRONG vs RIGHT

```
# WRONG — 2,000-line PR mixing feature + refactor + bug fix
"Add user authentication, refactor service layer, fix login bug, update docs"

# RIGHT — three separate PRs:
PR 1: "fix(auth): resolve session timeout race condition" (50 lines)
PR 2: "refactor(service): extract UserValidator into separate class" (120 lines)
PR 3: "feat(auth): add Google OAuth login" (300 lines)
```

### Branch Naming — WRONG vs RIGHT

```
# WRONG
my-branch
fix
johns-work
feature

# RIGHT
feat/PROJ-234-add-google-oauth
fix/PROJ-198-session-timeout-race
refactor/extract-payment-retry-policy
docs/update-deployment-guide
```

### .gitignore — Required Entries

```gitignore
# Java
target/
*.class
*.jar
!gradle-wrapper.jar
.gradle/

# Python
__pycache__/
*.pyc
*.pyo
.venv/
dist/
*.egg-info/

# IDE
.idea/
.vscode/
*.iml

# Environment
.env
.env.local
.env.*.local

# OS
.DS_Store
Thumbs.db
```
