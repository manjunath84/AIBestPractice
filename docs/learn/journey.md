# Journey

**Document role:** Learning
**Evidence note:** Each entry links to real files, real branches, or real PR explainers. Speculative milestones stay out of this file.

## 2026-04-14 — In progress on the current refactor branch: moved architecture policy into one authoritative RFC

What is changing on this branch:
- Bound architecture, support policy, and adapter contracts to `docs/rfcs/0001-portable-core-tool-adapters.md`
- Narrowed `README.md` and `AGENTS.md` to routing and startup guardrails
- Reclassified `docs/universal-context-bootstrap.md` and `docs/tool-support-matrix.md` as reference docs

Why this branch work matters:
- It removed the risk that README-style summaries or support tables quietly become policy
- It made future reviews auditable against named contracts instead of loose intent

Evidence:
- `docs/rfcs/0001-portable-core-tool-adapters.md`
- `README.md`
- `AGENTS.md`
- `docs/universal-context-bootstrap.md`
- `docs/tool-support-matrix.md`

## 2026-04-14 — In progress on the current refactor branch: defined universal context as a payload, not as one loading mechanism

What is changing on this branch:
- Formalized the distinction between portable-core compatibility and first-class adapter support
- Defined native discovery, thin shim, and one-step workaround as the three allowed loading paths
- Added a support matrix that names the actual discovery model per tool instead of making vague compatibility claims

Why this branch work matters:
- It made the repo honest about what is supported today
- It preserved the larger goal of opening the same project in different tools and still reaching the same basic context

Evidence:
- `docs/rfcs/0001-portable-core-tool-adapters.md`
- `docs/universal-context-bootstrap.md`
- `docs/tool-support-matrix.md`

## 2026-04-14 — In progress on the current refactor branch: tightened the workflow around plan review and agentic verification

What is changing on this branch:
- Added an opt-in `playbooks/senior-agentic-engineer-review.md`
- Strengthened the workflows and checklists so non-trivial changes require plan review and explicit verification
- Added an operator guide and learning layer so teaching material does not leak into policy

Why this branch work matters:
- It turned the repo into a better learning tool for agentic engineering rather than just a static rules bundle
- It made handoff quality, verification, and source-first doc updates part of the normal workflow

Evidence:
- `playbooks/senior-agentic-engineer-review.md`
- `workflows/feature-development.md`
- `workflows/bug-fixing.md`
- `checklists/ai-code-acceptance.md`
- `checklists/pre-pr.md`
- `docs/operator-guide.md`
