# Vibe Coding Notes

**Document role:** Learning
**Evidence rule:** Capture only patterns that changed a real file, workflow, or review outcome in this repo.

## What Is Working In This Repo

### 1. Keep policy in one place

On the current refactor branch, the most useful shift has been moving architecture and support decisions into one RFC instead of letting `README.md`, `AGENTS.md`, and support docs drift into shadow policy.

Evidence:
- `docs/rfcs/0001-portable-core-tool-adapters.md`
- `README.md`
- `AGENTS.md`

### 2. Treat context window as a budget

On the current refactor branch, the repo is easier to use when root context and tool adapters stay short, while detailed procedures live in `playbooks/` and the deep rationale lives in docs. Thin adapters reduce both token cost and drift risk.

Evidence:
- `AGENTS.md`
- `CLAUDE.md`
- `tool-configs/claude-code/README.md`
- `playbooks/`

### 3. Review plans before implementation for architectural work

Plan review catches bad boundaries and unsupported support claims earlier than code review. In this repo, that matters most for generator behavior, adapter scope, and cross-tool loading promises.

Evidence:
- `playbooks/plan.md`
- `workflows/feature-development.md`
- `docs/rfcs/0001-portable-core-tool-adapters.md`

### 4. Commands and playbooks should earn their maintenance cost

The current routing model on this branch uses two levels. Core routes cover planning, rule application, review, security, and migration safety. Opt-in or workflow-driven helpers such as `senior-agentic-engineer-review`, `tdd-loop`, `test`, and `dependency-audit` stay promoted where execution quality or deployment checks depend on them. The remaining playbooks stay available, but they are not treated as equal entrypoints.

Evidence:
- `README.md`
- `AGENTS.md`
- `docs/operator-guide.md`

### 5. Verification has to be part of the workflow

The useful pattern is not “change code, then maybe test.” The useful pattern is “state the verification path early, then make the work prove itself.” That is why the workflows and checklists call out reviewed plans, machine-checkable acceptance criteria, and PR explainers before non-trivial PRs open.

Evidence:
- `checklists/ai-code-acceptance.md`
- `checklists/pre-pr.md`
- `workflows/feature-development.md`

## Anti-Patterns To Avoid

- One giant root AI file that tries to teach, route, and define policy at the same time
- Summary docs that quietly overtake the real source of truth
- Duplicating the same procedure text in adapter files and canonical playbooks
- Promoting every playbook equally when only a few actually shape high-value review or shipping decisions
- Claiming tool support without naming the real discovery or workaround mechanism

## How This Repo Is Being Used As A Learning Lab

- The journey notes attach “why” explanations to real artifacts.
- The PR explainer template gives a reusable format when the governance docs require an explainer.
- The interview-prep layer stays useful only when it points back to real files, plans, and merged or explicitly in-progress work.
- New learning docs are most valuable when a real decision or recurring question makes them necessary.
