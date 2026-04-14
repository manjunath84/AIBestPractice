# RFC-0001: Portable Core and Tool Adapters

**Document role:** Authoritative
**Update rule:** Change this file first for architecture, support policy, and adapter-contract decisions.

## Status
Proposed

## Summary
AIBestPractice should have one authored root source of truth for shared instructions and a separate adapter layer for tool-specific assets. The portable core is `AGENTS.md`, `rules/`, `playbooks/`, `workflows/`, `checklists/`, `lessons/`, and the stack-specific `templates/*/AGENTS.md` starters. Tool-specific adapters live under `tool-configs/<tool>/`.

This RFC distinguishes portable-core compatibility from first-class adapter support. A tool may be able to consume the portable core without qualifying for a generated adapter.
The real product goal is universal context availability, not identical loading mechanics across every IDE and CLI.

## Problem
The repository claims to be reusable across multiple assistants, but the current application path is still shaped around one adapter stack:

- `scripts/apply.sh` links rule files into adapter-specific directories and emits command plus skill assets by default.
- `scripts/init-project.sh` treats a root adapter file as the primary generated context file.
- Stack templates existed only for the adapter root file, while `AGENTS.md` stayed generic rather than stack-specific.
- Slash command files, skill metadata, and hook JSON live in top-level directories, which makes tool-specific assets look universal.
- `workflows/context-management.md` and parts of `workflows/feature-development.md` depend on runtime-specific session controls.

The result is two conflicting stories:

1. The content model says the repo is portable.
2. The generator and layout still treat one tool family as the default execution path.

## Document Role Model

The repo uses four document roles:

- `Authoritative`: binding contracts and architecture policy only
- `Routing`: where to go next, not policy
- `Reference`: factual inventories, lookup tables, and implementation detail summaries
- `Learning`: teaching, reflection, and interview-facing material tied to real work

Current role assignments:

- `docs/rfcs/0001-portable-core-tool-adapters.md` = `Authoritative`
- `README.md`, `AGENTS.md`, and `docs/operator-guide.md` = `Routing`
- `docs/universal-context-bootstrap.md`, `docs/tool-support-matrix.md`, and `docs/research-notes.md` = `Reference`
- `docs/tool-decisions/` = `Reference`
- `docs/learn/` = `Learning`

Routing and reference docs may summarize this RFC. They must not define policy that is absent from it.

## Named Contracts

- `C1` canonical root contract: `AGENTS.md` is the only authored root AI file
- `C2` canonical procedure source: `playbooks/` hold authored procedures
- `C3` thin adapters only: adapters point back to source docs and do not redefine workflow prose
- `C4` universal context payload: overview, relevant rules, relevant playbooks, relevant workflows and checklists, verification expectations
- `C5` support-claim rule: no first-class support without an explicit tier and discovery mechanism
- `C6` workaround rule: one-step bootstrap only, never a second source of truth
- `C7` source-first update rule: change authoritative docs first, then routing and adapters
- `C8` non-trivial change governance: any non-trivial change requires a reviewed written plan before implementation and a PR explainer before opening the PR
- `C9` learning-doc boundary: learning docs may teach and summarize, but they must not introduce unique mandatory behavior absent from this RFC, workflows, or checklists
- `C10` routing consistency: any playbook required by a primary workflow must be promoted in the routing model as either a core route or an implementation helper

## Decisions

### 1. Canonical root file
`AGENTS.md` is the only authored root context file. Shared procedures live in `playbooks/`. Any root adapter files must stay thin and point back to canonical content instead of carrying their own parallel workflow prose.

### 2. Portable core
These directories are the reusable, tool-agnostic core:

- `AGENTS.md`
- `rules/`
- `playbooks/`
- `workflows/`
- `checklists/`
- `lessons/`
- stack-specific `templates/*/AGENTS.md`

### 3. Tool adapter layout
Tool-specific assets live under `tool-configs/<tool>/`. That includes:

- adapter templates
- slash command assets
- skill metadata
- hook examples
- tool-specific notes

### 4. Support levels
The repo uses two support levels:

- Portable-core compatible: a tool can consume `AGENTS.md`, `rules/`, and `playbooks/` directly, but the repo does not promise generated adapter files.
- First-class adapter supported: the repo ships explicit `tool-configs/<tool>/` assets and `scripts/apply.sh --tool <tool>` generation for that tool.

Universal context may be delivered through one of three loading tiers:

- Native root discovery
- Thin adapter shim
- One documented bootstrap workaround

The exact delivery model for each tool belongs in `docs/tool-support-matrix.md`.

### 5. Minimum context payload
Every supported loading path must expose the same minimum context payload on first use:

- project overview from `AGENTS.md`
- relevant files under `rules/`
- available `playbooks/`
- relevant `workflows/` and `checklists/`
- verification expectations

Adapters may change the delivery format. They must not change the payload.

### 6. Generator behavior
`scripts/apply.sh` and `scripts/init-project.sh` must generate canonical assets first, then emit selected adapters through `--tool claude-code|cursor|codex|all`.
The canonical assets land at the target root.
If a managed destination already contains different local content, the scripts must preserve the existing file, report the conflict, and exit non-zero instead of overwriting it silently.

### 7. First-class adapter scope
The current first-class adapter scope is:

- Claude
- Cursor
- Codex

Docs may mention other tools only as portable-core-compatible candidates or roadmap items. Do not claim first-class support until the repo ships a real adapter.

### 8. Bootstrap workaround convention
When a tool cannot be represented cleanly as native root discovery or a thin adapter shim, the repo may document one bootstrap workaround instead of shipping a generated adapter.

That workaround must:

- be one small step from a clean checkout
- point back to `AGENTS.md`, `rules/`, and `playbooks/`
- avoid creating a second source of truth

Do not add a new `--tool` target for workaround-only tools.

Any workaround must satisfy `C6` and stay outside adapter generation until the discovery contract is proven.

### 9. Non-trivial change governance
The repo defines `non-trivial` exactly once here.

A change is non-trivial if it:

- touches more than 2 repo-tracked files, or
- touches authoritative docs, generators, adapters, support claims, migrations, public API/schema/config contracts, or data-model boundaries

For any non-trivial change:

- a reviewed written plan is required before implementation
- a PR explainer is required before opening the PR

Downstream workflows, checklists, routing docs, and learning docs may reference this rule. They must not redefine it.

### 10. Routing model
The repo uses a two-tier routing model:

- Core routes:
  - `playbooks/plan.md`
  - `playbooks/apply-rules.md`
  - `playbooks/review.md`
  - `playbooks/security-check.md`
  - `playbooks/migration-check.md`
- Implementation helpers:
  - `playbooks/senior-agentic-engineer-review.md`
  - `playbooks/tdd-loop.md`
  - `playbooks/test.md`
  - `playbooks/dependency-audit.md`
- Reference-only:
  - `playbooks/refactor.md`
  - `playbooks/document.md`

If a primary workflow requires a playbook, that playbook must appear in either Core routes or Implementation helpers.

### 11. Learning-doc boundary
`docs/learn/` exists to teach from real repo work.

Learning docs may:

- explain why a change matters
- summarize trade-offs
- provide reusable explainer formats
- point back to real files, plans, and PRs

Learning docs must not:

- create unique mandatory behavior
- redefine policy that belongs in this RFC
- describe unmerged branch-local work as shipped history

### 12. Agentic review lens
“Senior Agentic Engineer” becomes an opt-in implementation helper for machine-checkable execution quality. It does not become the default root persona.

### 13. Future adapter expansion
The follow-up expansion order is:

1. GitHub Copilot
2. Windsurf
3. Antigravity, only after its repo-level instruction/config surface is verified

Before any new tool is added to `tool-configs/` or `scripts/apply.sh --tool`, it must pass this evaluation checklist:

- How does the tool discover repo instructions?
- Can it consume a canonical root file directly?
- Does it need generated config files?
- Does it have command, rules, or hook equivalents?
- Can the repo support it without duplicating canonical prose?

Before any new tool is claimed as first-class support, add a checked-in decision record under `docs/tool-decisions/` using the repo template. That record must state:

- tool name
- loading tier
- discovery model
- emitted or non-emitted adapter files
- checklist answers
- pass/fail decision
- why the decision is safe

## Non-Goals

- Perfect feature parity across every assistant
- Rewriting the rules themselves for each tool
- Adding a provider-specific runtime layer beyond the shipped adapters
- Adding Copilot, Windsurf, or Antigravity to `--tool` before their adapter contracts are verified

## Migration Plan

### PR0: Design review
- Add this RFC.
- Run an external AI review on the RFC and the current repo layout.
- Resolve or explicitly reject findings before implementation begins.

### PR1: Canonical core and generator
- Add stack-specific `AGENTS.md` templates.
- Generate `AGENTS.md` first.
- Emit adapter files by tool selection.
- Update root docs to describe portable core versus adapters.

### PR2: Playbooks and adapter split
- Create plain Markdown `playbooks/`.
- Move slash command, skill, and hook assets under `tool-configs/claude-code/`.
- Keep command and skill files as metadata wrappers around `playbooks/`, not as parallel authored procedures.
- Emit those assets only for `claude-code|all`.

### PR3: Workflow cleanup and agentic review
- Rewrite canonical workflows in runtime-neutral language.
- Add `playbooks/senior-agentic-engineer-review.md`.
- Keep runtime-specific instructions inside adapter docs only.

### PR4: Verification and cleanup
- Add `scripts/verify-portability.sh`.
- Fail if canonical docs contain provider-specific syntax or runtime terms.
- Remove stale duplicates once the checker passes.

### PR5: Adapter expansion planning
- Keep first-class adapter support limited to Claude, Cursor, and Codex in the current phase.
- Add `docs/universal-context-bootstrap.md` and `docs/tool-support-matrix.md` as the support contract for cross-tool loading.
- Write a support-matrix decision note for GitHub Copilot first.
- Evaluate Windsurf second against the same checklist.
- Leave Antigravity out of implementation scope until its repo-level instruction/config contract is confirmed.

### PR6: Source-of-truth and learning-layer cleanup
- Add `docs/operator-guide.md` as the routing entrypoint.
- Add `docs/learn/` as a light educational layer tied only to real repo work.
- Demote generic playbooks from the main routing surfaces without deleting them.
- Require source-first updates when workflows, support policy, or adapter contracts change.

### PR7: Governance and thin-adapter corrections
- Move non-trivial change governance into this RFC.
- Adopt the two-tier routing model.
- Rewrite Cursor assets as true pointer shims.
- Require branch-aware wording in learning docs until the work is merged.
- Add an auditable tool-decision record template for future adapter expansion.

## Backward Compatibility
- Existing Claude-oriented assets remain available until the portability checker is green.
- Root adapter files may stay present, but they must no longer be the authored source of truth.
- Codex continues to rely on `AGENTS.md` directly.
- The default adapter selection stays narrow (`claude-code`) so re-running the generator does not silently add every adapter to an existing project.

## Success Criteria
- There is exactly one authored root instruction file and one authored source for shared procedures.
- Canonical docs avoid provider-specific syntax and runtime controls.
- Scripts can emit the portable core plus selected adapters.
- A portability checker prevents regressions in canonical paths.
- Docs claim first-class adapter support only for Claude, Cursor, and Codex.
- Every tool mentioned in docs has an explicit loading tier and a concrete discovery or workaround mechanism.
- Universal context availability is defined as consistent payload, not identical tool behavior.
- `non-trivial` is defined exactly once in this RFC and downstream docs reuse that definition without restating thresholds.
- Learning docs contain no unique mandatory behavior absent from this RFC, workflows, or checklists.
- Every workflow-required playbook is promoted as either a core route or an implementation helper.
- Every future first-class support claim is backed by a checked-in decision record under `docs/tool-decisions/`.
- `C1` through `C10` are present in this RFC and later docs do not define policy outside them.

## Suggested External Review Prompt

```text
You have filesystem access to /Users/manjunathans/projects/AIBestPractice.

Review the current branch as a hostile architecture reviewer. Do not rely on README claims. Read the repo directly.

Start with:
1. docs/rfcs/0001-portable-core-tool-adapters.md
2. README.md
3. AGENTS.md
4. scripts/apply.sh, scripts/init-project.sh, scripts/sync.sh
5. templates/AGENTS.md.template, templates/generic/AGENTS.md
6. tool-configs/claude-code/templates/java-spring-boot/CLAUDE.md
7. tool-configs/claude-code/templates/python-fastapi/CLAUDE.md
8. playbooks/plan.md
9. tool-configs/claude-code/commands/plan.md
10. tool-configs/claude-code/skills/tdd-loop/SKILL.md
11. workflows/context-management.md, workflows/feature-development.md
12. tool-configs/cursor/.cursorrules.example
13. tool-configs/codex/README.md
14. tool-configs/claude-code/settings.json.example

If git is available, also inspect the branch diff against main.

Questions:
1. Does the RFC correctly identify the current lock-in points? Cite files and line numbers.
2. Does the proposed architecture actually create one canonical source of truth, or does it leave duplicate canonicals?
3. Are the phase boundaries safe, or is any phase still changing too many invariants at once?
4. What breaks for existing Claude users during the migration, if anything?
5. Which success criteria are missing or too vague to verify mechanically?
6. Is “Senior Agentic Engineer” scoped correctly as an opt-in review playbook, or would it distort the root context design?
7. What single change to the RFC would most improve the implementation odds?

Output format:
- Findings first, ordered by severity
- Every finding must cite file paths and line numbers
- Then: Missing acceptance criteria
- Then: Migration risks
- Then: Verdict = approve / approve with changes / rewrite

Hard rules:
- No vague praise
- No “overall solid” language
- If you claim a problem, point to the exact file and line
- If there is no signal on a question, say “no signal”
```
