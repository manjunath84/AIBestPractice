# Research Notes

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

Condensed research notes behind AIBestPractice.

This document is evidence, not canonical runtime guidance. It keeps source attributions and historical tool-specific examples that informed the portable-core design. Operational instructions live in `AGENTS.md`, `playbooks/`, `workflows/`, and `tool-configs/`.

## Sources Reviewed

- `block/ai-rules`
- `shanraisshan/claude-code-best-practice`
- `awattar/claude-code-best-practices`
- `LIDR-academy/ai-specs`
- `automata/aicodeguide`
- `hesreallyhim/awesome-claude-code`
- VirtusLab blog posts on AI rule writing
- HumanLayer blog posts on root context design
- Cursor blog posts on project rules and context loading
- Anthropic guidance for Claude Code workflows

## Core Findings

### 1. Context is the scarce resource
Anthropic and HumanLayer both stress that the root context must stay short and load-bearing. One of the Anthropic takeaways was that context quality degrades as the window fills, which matches HumanLayer's warning that too much non-universal detail causes the root file to be ignored.

Implication:
- keep the root file under roughly 100 lines when practical
- move detail into narrow rule files and task playbooks
- start fresh sessions when the context is polluted by dead ends

### 2. Narrow rule files outperform giant rule dumps
VirtusLab and LIDR both push toward small, scoped rules over one giant instruction blob. Contradictory guidance inside one file leads to inconsistent execution.

Implication:
- one concern per rule file
- separate unit-test guidance from integration-test guidance
- language rules and framework rules live in different files

### 3. Strong language beats soft suggestions
Multiple sources converge on the same pattern: weak wording invites the model to improvise. ALWAYS and NEVER produce cleaner compliance than "prefer", "consider", or "try to".

Implication:
- rules should be directive, not advisory
- playbooks should use concrete steps
- verification steps should be explicit, not implied

### 4. Verification is the highest-leverage guardrail
Anthropic's guidance repeatedly emphasizes providing tests, screenshots, or expected outputs so the model can check itself. LIDR and automata make the same point from the spec-first side: if the agent cannot verify the outcome, it will often stop at plausible-looking code.

Implication:
- every workflow ends with a machine-checkable verification step when possible
- playbooks must name concrete commands, diffs, or outputs
- visual changes need screenshots or explicit visual checks

### 5. Spec-first beats jump-to-code
LIDR and automata both argue for planning before editing, especially when the change crosses layers. Starting with implementation increases rework and hallucinated architecture.

Implication:
- planning is a first-class playbook
- feature workflows begin with scoping, impact analysis, and verification criteria
- agents should stop after the plan unless the user approves implementation

### 6. Systems improve when mistakes become rules
The recurring lesson from Boris Cherny, shanraisshan, and similar practitioner writeups is simple: every repeated mistake should become a permanent rule, checklist item, or workflow step.

Implication:
- `lessons/lessons.md` is part of the feedback loop
- rules are expected to evolve
- the repo is a living system, not a static template pack

## Structural Patterns Worth Keeping

### Multi-tool generation
`block/ai-rules` demonstrates a useful pattern: keep one canonical instruction source and generate or adapt tool-specific surfaces from it.

Why it matters here:
- portable core and tool adapters must stay separate
- adapters should wrap canonical content, not fork it

### Settings precedence and deny rules
The shanraisshan material is strong on the idea that local settings, managed settings, and deny lists need clear precedence. Even though AIBestPractice does not ship a full policy engine, the adapter examples still benefit from showing allow and deny patterns.

Why it matters here:
- tool-specific settings belong under `tool-configs/`
- safety constraints should remain deterministic where the tool supports them

### Session reset patterns
Anthropic and several practitioner guides recommend restarting when a session accumulates failed approaches. Older Claude-oriented notes referred to `/compact` and `/clear`; the portable translation is "summarize what still matters, then start a fresh session."

Why it matters here:
- canonical workflows should describe the strategy, not the product-specific button or slash command
- adapter docs can keep the product-specific mechanics

### Context session artifacts
LIDR's project-context-session pattern is useful even outside Claude Code: keep a concise, feature-scoped note when a task spans several sessions.

Why it matters here:
- workflows can recommend scoped handoff notes without binding to one tool runtime

## Root Context Design Decisions

HumanLayer's WHAT / WHY / HOW framing remains useful:
- WHAT: stack, structure, codebase map
- WHY: purpose and business context
- HOW: build, test, verification, and workflow constraints

Anthropic and HumanLayer also agree on what does not belong in the root file:
- detailed API docs
- long tutorials
- duplicated standards the codebase already makes obvious
- frequently changing minutiae
- giant file inventories

That combination is why AIBestPractice now treats `AGENTS.md` as the authored root contract and moves detail into `rules/` and `playbooks/`.

## Anti-Patterns to Avoid

| Wrong | Better |
|-------|--------|
| Giant one-shot feature prompt | Plan first, then execute one scoped task |
| One monolithic rules file | One concern per rule file |
| Root file full of domain minutiae | Root file as index plus operating contract |
| Trusting generated code without checks | Tests, diffs, and explicit verification |
| Hardcoded secrets or localhost assumptions | Environment-driven configuration |
| Rewriting whole codebases to "apply standards" | Incremental adoption on touched files |
| Tool-specific procedures in canonical docs | Portable workflow in core, mechanics in adapters |
| Letting repeated mistakes stay tribal knowledge | Record them in lessons, rules, or checklists |

## Practical Defaults

| Metric | Threshold | Why |
|--------|-----------|-----|
| Root context length | under 100 lines when practical | Keeps the root file load-bearing |
| Rule file length | under 200 lines when practical | Prevents contradiction and bloat |
| PR size | under 400 lines changed when practical | Easier review and safer rollback |
| Unit test coverage target | at least 80% | Strong default without overfitting |
| Integration test coverage target | at least 60% | Forces end-to-end checks where it matters |
| Repeated failed attempts before restart | 2 | Fresh context is cheaper than thrashing |
| Unit-test suite target | under 30 seconds when practical | Encourages frequent reruns |

## Portable-Core Interpretation

The most important translation this repo makes is conceptual:
- Claude-specific examples such as `CLAUDE.md`, `/compact`, or `Claude Code` stay valid as research evidence
- the canonical repo surfaces should describe the portable behavior instead
- tool-specific mechanics belong under `tool-configs/<tool>/`

That split preserves the source material without letting one runtime define the whole repository.
