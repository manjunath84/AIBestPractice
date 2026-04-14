# Retrofit Existing Project Workflow

Use this workflow to apply AIBestPractice to a project that already exists.
The goal: adopt rules gradually, without disrupting ongoing development.

## Prerequisites
- AIBestPractice cloned at `~/AIBestPractice`
- The project has at least some tests (if it has none, add tests before adopting rules — retrofitting untested code is dangerous)

---

## Steps

### 1. Read what's already there
```bash
cd /path/to/existing-project
ls -la
cat AGENTS.md 2>/dev/null || echo "No AGENTS.md yet"
cat README.md | head -50
```

Understand:
- What language and framework?
- What test framework is already used?
- Are there linter/formatter configs? (`.editorconfig`, `pom.xml` checkstyle, `.flake8`, `ruff.toml`)
- What CI system is in use?

### 2. Apply AIBestPractice with an explicit adapter set
```bash
~/AIBestPractice/scripts/apply.sh --target . --stack [java-spring-boot|python-fastapi|generic] --tool [claude-code|cursor|codex|all]
```

The script emits the portable core at the project root (`AGENTS.md`, `rules/`, `playbooks/`, `checklists/`, `workflows/`).
If a managed destination already contains different local content, the script preserves the existing file, reports the conflict, and exits non-zero instead of replacing it.

If `AGENTS.md` already exists:
- Read it
- Identify gaps: does it cover project overview, build or test commands, and rule references?
- Add missing sections using `templates/AGENTS.md.template` as a guide
- Do NOT delete existing custom instructions

If the project already has local files under `rules/`, `playbooks/`, `checklists/`, or `workflows/`:
- Review the reported conflicts
- Decide whether those files should stay local, move elsewhere, or be replaced by managed links
- Re-run `apply.sh` only after the conflict is resolved intentionally

### 3. Gap analysis
Use `playbooks/apply-rules.md` for an automated checklist, or manually check:

| What to check | Command |
|--------------|---------|
| Are there integration tests using H2 instead of real DB? | `grep -r "H2\|HSQLDB\|sqlite" --include="*.java" --include="*.py"` |
| Are there `Optional.get()` calls? | `grep -rn "\.get()" --include="*.java" \| grep -v "test"` |
| Are there field-injected `@Autowired`? | `grep -rn "@Autowired" --include="*.java" \| grep -v "constructor"` |
| Are there missing `@Valid` annotations? | `grep -B5 "@RequestBody" --include="*.java" -r \| grep -v "@Valid"` |
| Are there missing type hints? (Python) | `mypy --ignore-missing-imports src/` |
| Are there bare `except:` blocks? (Python) | `grep -rn "except:" --include="*.py"` |

### 4. Prioritize findings

Fix in this order (highest risk first):
1. **BLOCKERS** from `playbooks/security-check.md` — fix before anything else
2. Integration tests using H2/SQLite — replace with Testcontainers (one test class at a time)
3. `Optional.get()` without `isPresent()` — fix opportunistically when touching those files
4. Missing `@Valid` on controller endpoints — easy wins, low risk
5. Field injection → constructor injection — do one service at a time, run tests after each
6. Missing type hints (Python) — add when modifying files, enforce for new code

### 5. Gradual adoption strategy

NEVER try to retrofit all rules at once. Use the "boy scout rule":

> Leave any file you touch slightly better than you found it.

**Per file, when you modify it:**
- Add missing type hints (Python)
- Fix `Optional.get()` usage (Java)
- Verify `@Valid` is present on controller method (Java)
- Extract any method over 30 lines you happen to modify

**Per PR:**
- Run `playbooks/review.md` on changed files
- Fix any BLOCKER findings before merging
- Document SUGGESTION findings as tickets

### 6. Update AGENTS.md with project-specific lessons

After working in the project for a week, add a section:

```markdown
## Project-specific conventions
- [Something specific to THIS project that overrides or extends the shared rules]
- [Example: "All events are published via the Outbox pattern — see docs/adr/004-outbox.md"]
```

### 7. Record lessons

After any incident caused by a pattern the rules didn't prevent, record it:
```bash
# Add entry to ~/AIBestPractice/lessons/lessons.md
# Format: | Date | Mistake | Impact | Rule Added | Rule File |
```

---

## Anti-Patterns to Avoid When Retrofitting

- NEVER rewrite working tests to use Testcontainers all at once — that's a high-risk batch change. Do one at a time.
- NEVER add all rules to `AGENTS.md` as a dump — that violates the progressive disclosure principle. Reference rule files instead.
- NEVER fix "style" issues (naming, comments) in the same PR as bug fixes — it makes diffs unreadable.
- NEVER enable strict type checking (`mypy --strict`) on an entire existing Python codebase in one shot — it will produce thousands of errors. Enable per-module.
