# Feature Development Workflow

The standard loop for adding a new feature with AI assistance.

**Phases:** Plan → Implement → Test → Review → Ship

---

## Phase 1: Plan (before touching any code)

1. Run `/plan` or enter plan mode manually: press `Shift+Tab` in Claude Code.
2. Provide the feature requirement. Let AI explore the codebase and ask clarifying questions.
3. Get a written plan: which files change, what tests are needed, any migration required.
4. Review and approve the plan before proceeding.
5. For complex features: save the plan to `docs/plans/[feature].md` and commit it.

**Critical:** NEVER skip planning for anything that touches more than 2 files.

---

## Phase 2: Implement (TDD-driven)

1. Create a feature branch: `git checkout -b feat/[TICKET]-[description]`
2. Use `/tdd-loop` for each new method or endpoint.
3. Implement one layer at a time:
   - Domain model / schema first
   - Migration (if needed) — run `/migration-check` before applying
   - Repository
   - Service
   - Controller / Router
4. Run tests after completing each layer: `./mvnw test` or `uv run pytest tests/unit/`
5. Keep each commit focused: one logical change per commit.

**Context management:** Use `/compact` when context is ~50% full. Start a new Claude session for each new layer if context is cluttered.

---

## Phase 3: Test

1. Run full test suite (unit + integration): `./mvnw verify` or `uv run pytest`
2. Fix every failure before moving on.
3. Run `/test` on any service or repository that doesn't have adequate coverage.
4. Run `/security-check` on any code that handles user input or accesses the database.
5. Check coverage: if below 80% for unit tests, add tests before proceeding.

---

## Phase 4: Review

1. Run `/review` on the full diff: `git diff main...HEAD`
2. Fix all BLOCKER items before creating a PR.
3. Address all SUGGESTION items or create tickets for them.
4. Self-review the PR:
   - Read every line of the diff yourself
   - Verify the PR description explains *what* and *why*
   - Confirm CI passes

---

## Phase 5: Ship

1. Create PR against main/trunk.
2. Request exactly the reviewers who need to approve.
3. Respond to all review comments.
4. Merge only when CI passes and approvals are received.
5. Delete the feature branch after merging.
6. Deploy and monitor for the first 30 minutes (watch error rate, latency p95).

---

## Context Management During Development

| Signal | Action |
|--------|--------|
| Claude starts forgetting earlier instructions | `/compact Focus on [current task]` |
| Claude makes the same mistake twice | `/clear` and start fresh with a more specific prompt |
| Switching from implementation to test writing | Start a new Claude session |
| Context > 50% full | `/compact` |
| Debugging session growing long | Start fresh session with minimal reproduction case |
