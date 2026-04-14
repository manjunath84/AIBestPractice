# Research Notes

Condensed key learnings from source research that informed the design of AIBestPractice.
Sources analyzed: block/ai-rules, shanraisshan/claude-code-best-practice, awattar/claude-code-best-practices,
LIDR-academy/ai-specs, automata/aicodeguide, hesreallyhim/awesome-claude-code,
VirtusLab blog, HumanLayer blog, Cursor blog, Anthropic official guide.

---

## Philosophy: The Core Insights

### 1. Context Window Is Your Most Important Resource (Anthropic)
"Claude's context window fills up fast. Performance degrades as it fills."
→ Keep CLAUDE.md under 100 lines. Use `@import` for details. Use skills for domain knowledge.
→ Use subagents for exploration so your main context isn't consumed by file reads.
→ Use `/compact` at ~50% context. Use `/clear` when context has failed approaches.

### 2. SRP for Rules (VirtusLab)
Rules only work when they are small, narrow, and scoped. Contradictory instructions in the
same file cause model confusion. Unit test rules (mocking allowed) and integration test rules
(no mocks) MUST be in separate files.
→ One concern per rule file. Never a monolithic rule document.

### 3. Strong Language (VirtusLab, LIDR)
"Weak language invites the model to make independent decisions rather than follow instructions."
ALWAYS/NEVER beats "prefer"/"try to" by a significant margin.
→ Every rule in this repo uses ALWAYS or NEVER — never "prefer" or "try to".

### 4. Progressive Disclosure (HumanLayer, Anthropic)
"The more non-universally-applicable information you include, the more Claude ignores your entire file."
A bloated CLAUDE.md causes indiscriminate dismissal. The root file must be < 100 lines.
Domain-specific knowledge belongs in rule files, loaded only when relevant.
→ CLAUDE.md = table of contents + quick-reference. Details = rule files.

### 5. Verification Is the Highest Leverage (Anthropic)
"Include tests, screenshots, or expected outputs so Claude can check itself. This is the single
highest-leverage thing you can do."
Without a way to verify, AI produces plausible-looking code with subtle bugs.
→ Every workflow ends with a verification step. TDD loop enforces Red first.

### 6. Living System (Boris Cherny, shanraisshan)
"Every mistake becomes a rule. This is the #1 tip from the creator of Claude Code."
→ lessons/lessons.md is not optional. It is the compounding advantage.

### 7. Spec-First, Not Code-First (LIDR, automata/aicodeguide)
"Starting code-first leads to hallucinations and rework. PRD-first prevents both."
The three-phase workflow (Enrich → Plan → Develop) consistently outperforms jump-to-code.
→ /plan command, workflows/feature-development.md enforce this.

---

## Structural Patterns

### block/ai-rules: Multi-Tool Generation
Single `ai-rules/` directory as source. `ai-rules generate` produces Claude, Cursor, Codex configs.
Symlink mode: one AGENTS.md, symlinked as CLAUDE.md / GEMINI.md / etc.
→ Adopted: `scripts/apply.sh` creates symlinks from a single source.

### shanraisshan: Five-Tier Settings Hierarchy
1. Managed (org-enforced) → 2. CLI args → 3. settings.local.json → 4. settings.json → 5. ~/.claude/settings.json
Deny rules always have highest precedence.
→ Adopted: `tool-configs/claude-code/settings.json.example` demonstrates allow + deny patterns.

### LIDR: Context Session Files
`.claude/sessions/context_session_{feature_name}.md` as per-feature context.
→ Documented as a pattern in workflows/feature-development.md.

### awattar: Adaptive Workflow Selection
/issue command has four workflow modes: Standard / Exploration / Test-First / Rapid Prototype.
→ Referenced in commands/plan.md. Not implemented as separate commands (YAGNI at this stage).

### awesome-claude-code: Hook Communication (HCOM)
Lightweight CLI for real-time messaging between Claude sub-agents using hooks + @-mention targeting.
→ Noted as advanced pattern for future addition when multi-agent workflows are needed.

---

## CLAUDE.md Design Decisions

### What to Include (both HumanLayer and Anthropic agree)
- Bash commands Claude can't guess
- Code style rules that differ from defaults
- Testing instructions and preferred test runners
- Repository etiquette (branch naming, PR conventions)
- Architectural decisions specific to the project
- Developer environment quirks (required env vars)
- Common gotchas

### What to Exclude (both sources agree)
- Anything Claude can figure out by reading code
- Standard language conventions Claude already knows
- Detailed API documentation (link to docs instead)
- Information that changes frequently
- Long explanations or tutorials
- File-by-file descriptions
- "Write clean code" and similar platitudes

### WHAT/WHY/HOW Structure (HumanLayer)
Every effective CLAUDE.md has three sections:
- **WHAT**: Tech stack, project structure, codebase map
- **WHY**: Project purpose, what each component does
- **HOW**: Build commands, test execution, verification methods, tool preferences
→ Adopted in all templates.

---

## Anti-Patterns to Avoid (from automata/aicodeguide)

These are the most concrete WRONG vs RIGHT examples from research:

| Wrong | Right |
|-------|-------|
| "Build me a pet store app" | "You're a senior engineer. We're building an inventory system with these specific requirements..." |
| Single giant prompt for entire feature | PRD → 10-15 tasks → one task per prompt |
| Accept all generated code without review | Review, test, verify against spec |
| No AGENTS.md or rules | AGENTS.md with tech stack, conventions, structure |
| Trust AI output blindly | Treat AI as junior developer; verify output |
| Hardcode credentials | Environment variables always |
| Test only happy path | Property-based testing across full valid domain |
| Start from blank | Skeleton classes first, let AI fill gaps |
| Code-first | PRD-first to prevent hallucinations |

---

## Key Numbers and Thresholds

| Metric | Threshold | Source |
|--------|-----------|--------|
| CLAUDE.md lines | < 100 (root) | HumanLayer + Anthropic |
| Rule file lines | < 200 | VirtusLab + this repo |
| PR size | < 400 lines changed | awattar (measured: median 118 lines) |
| Unit test coverage | ≥ 80% | LIDR (enforces 90%), conservative default |
| Integration test coverage | ≥ 60% | This repo |
| Context to compact | ~50% | Anthropic |
| Context to clear | After 2 failed corrections | Anthropic |
| Test suite target | Under 30 seconds for unit tests | awattar |
| Commit frequency | At least hourly during active work | shanraisshan |
