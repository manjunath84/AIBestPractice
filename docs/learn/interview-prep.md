# Interview Prep

**Document role:** Learning
**Evidence rule:** Every answer in this file must trace back to real files, real plans, or merged PRs. If a change is still branch-local, say that it is in progress instead of presenting it as shipped work.

## Status Note

The portability and governance refactor described below is still in progress on the current branch until it is merged.

## 30-Second Version

AIBestPractice is a repo I use to learn AI-assisted engineering by turning recurring assistant mistakes into reusable rules, playbooks, and thin tool adapters. On the current refactor branch, I am tightening it around one authored root context file, `AGENTS.md`, while an RFC defines the architecture and support policy. That lets me practice context budgeting, cross-tool portability, and agentic verification without duplicating instructions across IDEs and CLIs.

Evidence:
- `README.md`
- `AGENTS.md`
- `docs/rfcs/0001-portable-core-tool-adapters.md`

## 2-Minute Version

AIBestPractice started as a reusable rules-and-templates repo, but the more interesting engineering challenge became how to make the same project context work across different AI tools without letting every adapter become its own source of truth. On the current refactor branch, I am separating three layers: authoritative policy in the RFC, routing surfaces like `README.md` and `AGENTS.md`, and reference or learning docs that explain how the system works. On top of that, the support model distinguishes between tools that can consume the portable core directly and tools that deserve a first-class generated adapter. That design is forcing me to think about architecture contracts, context-window cost, and review discipline in a concrete way instead of treating prompt files as magic.

Evidence:
- `docs/rfcs/0001-portable-core-tool-adapters.md`
- `docs/universal-context-bootstrap.md`
- `docs/tool-support-matrix.md`
- `docs/operator-guide.md`

## 5-Minute Walkthrough

The project solves a real coordination problem in AI-assisted development: the same repo often gets opened in multiple tools, but each tool encourages its own prompt file, command set, and workflow conventions. If you let every tool define policy, drift becomes inevitable. On the current refactor branch, I am moving the repo toward one RFC and one authored root context file as the authoritative answer. Shared rules and procedures live in modular `rules/` and `playbooks/`, while tool-specific files stay thin and point back to that canonical content.

The next important design choice is honesty about support. The repo should not pretend every tool auto-loads the same way. Instead, the branch defines a minimum context payload and allows three delivery paths: native discovery, a thin shim, or one documented workaround. That makes support claims testable and avoids promising adapters before their discovery contract is known.

The learning value for me is in the workflow discipline around those decisions. Non-trivial changes on this branch need a reviewed plan before implementation. Verification has to be explicit. PR explainers are drafted before opening non-trivial PRs so the “why” stays attached to the change. The repo becomes both a reusable toolkit and a record of how I think through AI-assisted engineering trade-offs.

Evidence:
- `playbooks/plan.md`
- `playbooks/senior-agentic-engineer-review.md`
- `workflows/feature-development.md`
- `checklists/ai-code-acceptance.md`
- `docs/learn/prs/template.md`

## STAR Story Rule

- Only turn a change into a STAR story after it has a real merged PR or a stable, reviewable explainer.
- Keep each story tied to a specific decision, trade-off, and verification path.
- Point back to files, RFC sections, and PR explainers instead of relying on memory alone.

## Evidence Map

- Repo purpose and portable-core framing:
  - `README.md`
  - `AGENTS.md`
- Architecture and support contracts:
  - `docs/rfcs/0001-portable-core-tool-adapters.md`
- Cross-tool loading model:
  - `docs/universal-context-bootstrap.md`
- Current support claims:
  - `docs/tool-support-matrix.md`
- Workflow and agentic-review discipline:
  - `workflows/feature-development.md`
  - `checklists/ai-code-acceptance.md`
  - `playbooks/senior-agentic-engineer-review.md`
