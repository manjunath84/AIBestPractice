# AIBestPractice

A modular, living repository of AI-assisted coding rules, templates, and workflows.  
It is a single source of truth you can symlink, copy, or import into any project — new or existing.

## What Problem This Solves

AI coding assistants (Claude Code, Cursor, Copilot) make predictable, repeatable mistakes:
- Writing integration tests with mocks
- Using `Optional.get()` without checking presence
- Generating N+1 database queries
- Omitting `@Valid` on Spring controllers
- Hardcoding `localhost` instead of reading from config

This repository turns each discovered mistake into a permanent rule that applies to every future project.

## Quick Start

### Apply to a new project
```bash
git clone https://github.com/yourusername/AIBestPractice.git ~/AIBestPractice
cd ~/AIBestPractice
./scripts/apply.sh --target /path/to/new-project --stack java-spring-boot
```

### Apply to an existing project
```bash
./scripts/apply.sh --target /path/to/existing-project --stack python-fastapi
# Then see workflows/retrofit-existing-project.md for gradual adoption guidance
```

### Interactive project initializer
```bash
./scripts/init-project.sh
# Prompts for stack, project name, and generates context files
```

## Repository Structure

```
AIBestPractice/
├── CLAUDE.md                    # Root context (< 100 lines) for Claude Code
├── AGENTS.md                    # Universal equivalent for Cursor / Codex / Gemini
├── rules/                       # Modular rules — one concern per file
│   ├── general.md               # Project-agnostic: naming, structure, git, error handling
│   ├── java.md                  # Java 21+: records, sealed types, Optional, Stream, SLF4J
│   ├── python.md                # Python 3.11+: type hints, dataclasses, Pydantic, pathlib
│   ├── spring-boot.md           # Spring-specific: constructor injection, @Valid, profiles
│   ├── fastapi.md               # FastAPI: Pydantic models, dependency injection
│   ├── api-design.md            # REST: naming, versioning, pagination, errors
│   ├── database.md              # Migrations, naming, indexing, backwards compatibility
│   ├── security.md              # Input validation, secrets, auth, OWASP Top 10
│   ├── testing-unit.md          # Unit tests (mocking ALLOWED, AAA pattern)
│   ├── testing-integration.md   # Integration tests (NO mocks, real DB, Testcontainers)
│   ├── testing-general.md       # Shared: naming, coverage, TDD workflow
│   ├── git.md                   # Conventional commits, branch strategy, PR size
│   ├── code-review.md           # Checklist before accepting AI-generated code
│   ├── documentation.md         # When/how to document, ADRs, README standards
│   └── performance.md           # Profiling first, N+1 prevention, caching
├── templates/                   # Copy-paste starters
│   ├── CLAUDE.md.template       # Fill-in-the-blanks CLAUDE.md (WHAT/WHY/HOW)
│   ├── AGENTS.md.template       # Universal equivalent
│   ├── java-spring-boot/        # Complete starter for Spring Boot projects
│   ├── python-fastapi/          # Complete starter for FastAPI projects
│   └── generic/                 # Language-agnostic starter
├── commands/                    # Slash commands (.claude/commands/)
├── skills/                      # Claude Code skills (.claude/skills/)
├── hooks/                       # Deterministic guardrails (settings.json examples)
├── workflows/                   # End-to-end workflow guides
├── lessons/                     # Self-improving knowledge base
│   ├── lessons.md               # Running log: AI mistake → rule
│   └── anti-patterns.md         # Common AI anti-patterns + prevention
├── checklists/                  # Quick-reference checklists
├── tool-configs/                # Config examples for Claude Code, Cursor, Codex
├── scripts/                     # Automation
│   ├── apply.sh                 # Symlink/copy rules into a target project
│   ├── sync.sh                  # Pull latest rules into linked projects
│   └── init-project.sh          # Interactive: choose stack → generate context files
└── CHANGELOG.md
```

## Supported Stacks

| Stack | Template | Rules applied |
|-------|----------|--------------|
| `java-spring-boot` | `templates/java-spring-boot/` | general, java, spring-boot, api-design, database, security, testing-*, git |
| `python-fastapi` | `templates/python-fastapi/` | general, python, fastapi, api-design, database, security, testing-*, git |
| `generic` | `templates/generic/` | general, api-design, security, testing-general, git |

## The Living System Pattern

When AI makes a mistake in any project:

1. Record it in `lessons/lessons.md` — mistake, date, project, impact
2. Identify which rule file it belongs to
3. Add/strengthen the rule in that file using ALWAYS/NEVER language
4. Run `./scripts/sync.sh` to propagate the update to all linked projects

The goal: every mistake is made once, then becomes a permanent guard.

## Philosophy

These rules are distilled from:
- [Anthropic's official Claude Code best practices](https://www.anthropic.com/engineering/claude-code-best-practices)
- [HumanLayer's CLAUDE.md guide](https://www.humanlayer.dev/blog/writing-a-good-claude-md)
- [VirtusLab's rule-writing methodology](https://virtuslab.com/blog/ai/how-to-write-rules-for-ai)
- [block/ai-rules](https://github.com/block/ai-rules) multi-agent rule management patterns
- Lessons learned from real Java/Python projects

See `docs/research-notes.md` for full source analysis.
