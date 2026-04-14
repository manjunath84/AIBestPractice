# Operator Guide

**Document role:** Routing
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Use this file to route work. It does not define architecture or support policy on its own.

## Start With the Right Layer

- Architecture, support policy, adapter contracts, or source-of-truth changes:
  - Read `docs/rfcs/0001-portable-core-tool-adapters.md`
  - Then use `playbooks/plan.md`
- Cross-tool loading behavior or workaround questions:
  - Read `docs/universal-context-bootstrap.md`
- Current support status by tool:
  - Read `docs/tool-support-matrix.md`
- Prompt-design rationale, context budgeting, and research background:
  - Read `docs/research-notes.md`

## Core Routes

- Plan or review a non-trivial change:
  - `playbooks/plan.md`
- Apply this system to an existing repo:
  - `playbooks/apply-rules.md`
- Review a diff or PR:
  - `playbooks/review.md`
- Check a security-sensitive change:
  - `playbooks/security-check.md`
- Validate migration safety:
  - `playbooks/migration-check.md`

## Implementation Helpers

These are part of normal execution when the workflow calls for them:

- `playbooks/senior-agentic-engineer-review.md` for opt-in autonomous or multi-step execution review
- `playbooks/tdd-loop.md`
- `playbooks/test.md`
- `playbooks/dependency-audit.md`

## Reference-Only Playbooks

These remain available, but they are not promoted as primary routing entrypoints:

- `playbooks/refactor.md`
- `playbooks/document.md`

## Learning Layer

Use `docs/learn/` when you want teaching material that stays tied to real repo work:

- `docs/learn/journey.md` for reverse-chronological project notes
- `docs/learn/vibe-coding-notes.md` for context-strategy and agentic-engineering lessons
- `docs/learn/prs/template.md` before opening a non-trivial PR
- `docs/learn/interview-prep.md` for evidence-backed interview framing

## Guardrail

If a routing or reference doc appears to conflict with the RFC, the RFC wins.
