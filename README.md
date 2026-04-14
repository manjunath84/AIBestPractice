# AIBestPractice

A modular, living repository of AI-assisted coding rules, templates, playbooks, and adapter assets.
The authored source of truth is portable. Tool-specific files are emitted as adapters.

## What Problem This Solves

AI coding assistants make repeatable mistakes:
- Writing integration tests with mocks
- Using `Optional.get()` without checking presence
- Generating N+1 database queries
- Omitting `@Valid` on Spring controllers
- Hardcoding `localhost` instead of reading from config

This repository turns each discovered mistake into a durable rule that can be applied across projects.

## Portable Core vs Tool Adapters

The repo is split deliberately:

- Portable core: `AGENTS.md`, `rules/`, `playbooks/`, `workflows/`, `checklists/`, `lessons/`
- Tool adapters: `tool-configs/claude-code/`, `tool-configs/cursor/`, `tool-configs/codex/`

`AGENTS.md` is the only authored root context file. Root adapter files stay thin and point back to it.

## Quick Start

### Apply to a project
```bash
git clone https://github.com/yourusername/AIBestPractice.git ~/AIBestPractice
cd ~/AIBestPractice
./scripts/apply.sh --target /path/to/project --stack java-spring-boot --tool all
```

### Choose a single adapter set
```bash
./scripts/apply.sh --target /path/to/project --stack python-fastapi --tool cursor
./scripts/apply.sh --target /path/to/project --stack generic --tool codex
```

### Interactive project initializer
```bash
./scripts/init-project.sh --tool all
```

## Repository Structure

```text
AIBestPractice/
├── AGENTS.md                         # Authored root context file
├── CLAUDE.md                         # Thin adapter for Claude users of this repo
├── rules/                            # Modular rules — one concern per file
├── playbooks/                        # Portable task playbooks
├── workflows/                        # Portable end-to-end workflows
├── checklists/                       # Quick-reference acceptance lists
├── lessons/                          # Running log of mistakes that became rules
├── templates/                        # Stack-specific AGENTS templates
│   ├── AGENTS.md.template
│   ├── generic/AGENTS.md
│   ├── java-spring-boot/AGENTS.md
│   └── python-fastapi/AGENTS.md
├── tool-configs/
│   ├── claude-code/                  # Claude-only templates, commands, skills, hooks
│   ├── cursor/                       # Cursor adapter assets
│   └── codex/                        # Codex-specific notes
├── scripts/
│   ├── apply.sh                      # Emit canonical core plus selected adapters
│   ├── init-project.sh               # Interactive bootstrapper
│   ├── sync.sh                       # Check linked projects for dead symlinks
│   └── verify-portability.sh         # Guard canonical docs against adapter syntax
└── docs/rfcs/0001-portable-core-tool-adapters.md
```

## Supported Stacks

| Stack | Canonical template | Rules applied |
|-------|--------------------|---------------|
| `java-spring-boot` | `templates/java-spring-boot/AGENTS.md` | general, java, spring-boot, api-design, database, security, testing-*, git |
| `python-fastapi` | `templates/python-fastapi/AGENTS.md` | general, python, fastapi, api-design, database, security, testing-*, git |
| `generic` | `templates/generic/AGENTS.md` | general, api-design, security, testing-general, git |

## Supported Adapters

| Tool | Output |
|------|--------|
| `claude-code` | root adapter file, command assets, skill assets, hook examples, settings example |
| `cursor` | `.cursorrules` |
| `codex` | `AGENTS.md` plus optional `.codex/README.md` notes |
| `all` | canonical files plus every supported adapter |

## The Living System Pattern

When AI makes a mistake in any project:

1. Record it in `lessons/lessons.md`
2. Identify which rule file owns the mistake
3. Strengthen that rule using ALWAYS/NEVER language
4. Re-run `./scripts/apply.sh` or verify linked projects with `./scripts/sync.sh`

The goal is simple: every mistake is made once, then prevented permanently.

## Design Notes

- See `docs/rfcs/0001-portable-core-tool-adapters.md` for the portability architecture and migration rationale.
- See `docs/research-notes.md` for the prompt-design and workflow principles behind the repo.
