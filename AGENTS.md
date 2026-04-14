# AGENTS.md

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Portable source of truth for AIBestPractice.

## What This Repository Is
AIBestPractice is a modular repository of AI-assisted coding rules, templates, playbooks, workflows, and adapter assets. Apply the portable core first, then emit tool-specific adapters only when needed.

## Architecture
- Portable core:
  - `rules/` — one rule file per concern
  - `playbooks/` — reusable task playbooks
  - `workflows/` — end-to-end guides
  - `checklists/` — acceptance lists before commit, PR, deploy, or merge
  - `lessons/` — mistake log that feeds back into rules
  - `templates/*/AGENTS.md` — stack-specific canonical starters
- Tool adapters:
  - `tool-configs/claude-code/`
  - `tool-configs/cursor/`
  - `tool-configs/codex/`
  - first-class adapter support is intentionally limited to those three tool families
  - see the reference docs for loading tiers and support details
- Scripts:
  - `scripts/apply.sh`
  - `scripts/init-project.sh`
  - `scripts/sync.sh`
  - `scripts/verify-portability.sh`

## How to Apply to a Project
```bash
# Emit canonical files plus the default Claude adapter set
./scripts/apply.sh --target /path/to/project --stack python-fastapi --tool claude-code

# Emit canonical files plus a single adapter set
./scripts/apply.sh --target /path/to/project --stack generic --tool codex

# Interactive setup
./scripts/init-project.sh --tool claude-code
```

## Core Principles
1. **One canonical root file** — `AGENTS.md` is authored once. Root adapters stay thin.
2. **Progressive disclosure** — Root context stays short. Details live in `rules/` and `playbooks/`.
3. **SRP for rules** — One concern per file. Unit and integration guidance remain separate.
4. **Strong language** — Use ALWAYS/NEVER/IMPORTANT. Never use "prefer", "try to", or "maybe".
5. **Living system** — Every recurring AI mistake becomes a rule in `lessons/lessons.md`.
6. **Verify results** — Every workflow needs a machine-checkable verification step where possible.

## Rules Quick-Reference
ALWAYS read the relevant rule file before editing that domain:

| Domain | Rule file |
|--------|-----------|
| General code quality | `rules/general.md` |
| Java 21+ | `rules/java.md` |
| Python 3.11+ | `rules/python.md` |
| Spring Boot | `rules/spring-boot.md` |
| FastAPI | `rules/fastapi.md` |
| Security | `rules/security.md` |
| Unit tests | `rules/testing-unit.md` |
| Integration tests | `rules/testing-integration.md` |
| Testing (shared) | `rules/testing-general.md` |
| API design | `rules/api-design.md` |
| Database | `rules/database.md` |
| Git / commits | `rules/git.md` |
| Code review | `rules/code-review.md` |
| Documentation | `rules/documentation.md` |
| Performance | `rules/performance.md` |

## Core Routes
- `playbooks/plan.md`
- `playbooks/apply-rules.md`
- `playbooks/review.md`
- `playbooks/security-check.md`
- `playbooks/migration-check.md`

## Implementation Helpers
- `playbooks/senior-agentic-engineer-review.md`
- `playbooks/tdd-loop.md`
- `playbooks/test.md`
- `playbooks/dependency-audit.md`

## Reference-Only Playbooks
- `playbooks/refactor.md`
- `playbooks/document.md`

## Operator Routing
- Use `docs/operator-guide.md` to choose the right playbook or reference doc for the task.
- Use `docs/learn/` when you need the teaching layer, project journey, or interview-facing explanations.

## Change Management
- Read `docs/rfcs/0001-portable-core-tool-adapters.md` before changing generators or adapter layout.
- Read `docs/universal-context-bootstrap.md` before changing support claims or adding new tool-loading paths.
- Run `scripts/verify-portability.sh` before claiming canonical docs are adapter-free.
- Do not add a new `--tool` target until the tool has a verified adapter contract and a written evaluation against the expansion checklist in the RFC.
