# AIBestPractice

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

A modular, living repository of AI-assisted coding rules, templates, playbooks, and adapter assets.
The authored source of truth is portable. Tool-specific files are emitted as adapters.

This repo keeps shared guidance in `AGENTS.md`, `rules/`, `playbooks/`, `workflows/`, and `checklists/`, then adds thin tool-specific adapters only when a tool needs them. The authoritative policy and support model live in the RFC and reference docs linked below.

## Start Here

Use these entrypoints instead of treating this README as policy:

- Task routing: `docs/operator-guide.md`
- Architecture and binding contracts: `docs/rfcs/0001-portable-core-tool-adapters.md`
- Cross-tool loading details: `docs/universal-context-bootstrap.md`
- Current support status by tool: `docs/tool-support-matrix.md`
- Learning and portfolio-facing notes: `docs/learn/`

## Quick Start

### Apply to a project
```bash
git clone https://github.com/yourusername/AIBestPractice.git ~/AIBestPractice
cd ~/AIBestPractice
./scripts/apply.sh --target /path/to/project --stack java-spring-boot --tool claude-code
```

### Choose adapter output
```bash
./scripts/apply.sh --target /path/to/project --stack python-fastapi --tool cursor
./scripts/apply.sh --target /path/to/project --stack generic --tool codex
# only if the target should carry every adapter
./scripts/apply.sh --target /path/to/project --stack java-spring-boot --tool all
```

### Interactive project initializer
```bash
./scripts/init-project.sh --tool claude-code
```

`apply.sh` emits the portable core at the target root: `AGENTS.md`, `rules/`, `playbooks/`, `checklists/`, and `workflows/`. If those managed paths already contain different local files, the script preserves the existing files, reports the conflicts, and exits non-zero instead of overwriting them.

## Routing Model

Core routes:
- `playbooks/plan.md`
- `playbooks/apply-rules.md`
- `playbooks/review.md`
- `playbooks/security-check.md`
- `playbooks/migration-check.md`
- `playbooks/senior-agentic-engineer-review.md`

Implementation helpers:
- `playbooks/tdd-loop.md`
- `playbooks/test.md`

Reference-only playbooks:
- `playbooks/refactor.md`
- `playbooks/document.md`
- `playbooks/dependency-audit.md`

## Reference Docs

- Support tiers and current tool status: `docs/tool-support-matrix.md`
- Loading model and bootstrap rules: `docs/universal-context-bootstrap.md`
- Architecture policy and governance: `docs/rfcs/0001-portable-core-tool-adapters.md`
- Research background: `docs/research-notes.md`
- Learning layer: `docs/learn/`
