# RFC-0001: Portable Core and Tool Adapters

## Status
Proposed

## Summary
AIBestPractice should have one authored root source of truth for shared instructions and a separate adapter layer for tool-specific assets. The portable core is `AGENTS.md`, `rules/`, `playbooks/`, `workflows/`, `checklists/`, and `lessons/`. Tool-specific adapters live under `tool-configs/<tool>/`.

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

## Decisions

### 1. Canonical root file
`AGENTS.md` is the only authored root context file. Any root adapter files must stay thin and point back to `AGENTS.md`.

### 2. Portable core
These directories are the reusable, tool-agnostic core:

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

### 4. Generator behavior
`scripts/apply.sh` and `scripts/init-project.sh` must generate canonical assets first, then emit selected adapters through `--tool claude-code|cursor|codex|all`.

### 5. Supported tools
This migration covers:

- Claude
- Cursor
- Codex

Claims for other tools stay out of the docs until the repo ships a real adapter.

### 6. Agentic review lens
“Senior Agentic Engineer” becomes an opt-in review playbook for machine-checkable execution quality. It does not become the default root persona.

## Non-Goals

- Perfect feature parity across every assistant
- Rewriting the rules themselves for each tool
- Adding a provider-specific runtime layer beyond the shipped adapters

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
- Emit those assets only for `claude-code|all`.

### PR3: Workflow cleanup and agentic review
- Rewrite canonical workflows in runtime-neutral language.
- Add `playbooks/senior-agentic-engineer-review.md`.
- Keep runtime-specific instructions inside adapter docs only.

### PR4: Verification and cleanup
- Add `scripts/verify-portability.sh`.
- Fail if canonical docs contain provider-specific syntax or runtime terms.
- Remove stale duplicates once the checker passes.

## Backward Compatibility
- Existing Claude-oriented assets remain available until the portability checker is green.
- Root adapter files may stay present, but they must no longer be the authored source of truth.
- Codex continues to rely on `AGENTS.md` directly.

## Success Criteria
- There is exactly one authored root instruction file.
- Canonical docs avoid provider-specific syntax and runtime controls.
- Scripts can emit the portable core plus selected adapters.
- A portability checker prevents regressions in canonical paths.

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
