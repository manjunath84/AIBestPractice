# Feature Development Workflow

The standard loop for adding a new feature with AI assistance.

**Phases:** Plan → Implement → Test → Review → Ship

---

## Phase 1: Plan (before touching any code)

1. Follow `playbooks/plan.md` or the planning workflow built into your tool.
2. If the change is non-trivial under the RFC definition, a reviewed written plan is mandatory before implementation.
3. Provide the feature requirement. Let the assistant explore the codebase and ask clarifying questions.
4. Get a written plan: which files change, what tests are needed, whether any migration is required, which source docs must change first, and how the result will be verified.
5. Review and approve the plan before proceeding.
6. For any non-trivial change under the RFC definition: save the plan to `docs/plans/[feature].md` and commit it.

**Critical:** NEVER skip planning for non-trivial work as defined in the RFC.

---

## Phase 2: Implement (TDD-driven)

1. Create a feature branch: `git checkout -b feat/[TICKET]-[description]`
2. Use `playbooks/tdd-loop.md` for each new method or endpoint.
3. Implement one layer at a time:
   - Domain model / schema first
   - Migration (if needed) — run `playbooks/migration-check.md` before applying
   - Repository
   - Service
   - Controller / Router
4. Run tests after completing each layer: `./mvnw test` or `uv run pytest tests/unit/`
5. Keep each commit focused: one logical change per commit.

**Context management:** If the working context gets noisy, write a short status summary and continue in a fresh session for the next layer.

---

## Phase 3: Test

1. Run full test suite (unit + integration): `./mvnw verify` or `uv run pytest`
2. Fix every failure before moving on.
3. Follow `playbooks/test.md` for any service or repository that still lacks adequate coverage.
4. Follow `playbooks/security-check.md` on any code that handles user input or accesses the database.
5. Check coverage: if below 80% for unit tests, add tests before proceeding.

---

## Phase 4: Review

1. Run `playbooks/review.md` on the full diff: `git diff main...HEAD`
2. Fix all BLOCKER items before creating a PR.
3. Address all SUGGESTION items or create tickets for them.
4. Self-review the PR:
   - Read every line of the diff yourself
   - Verify the PR description explains *what* and *why*
   - Confirm any workflow, rule, or support-policy change updated the authoritative source before routing docs or adapters
   - Confirm CI passes

---

## Phase 5: Ship

1. For any non-trivial PR under the RFC definition, draft a PR explainer before opening the PR. Save it to `docs/learn/prs/[feature-or-branch].md`.
2. Create PR against main/trunk.
3. Request exactly the reviewers who need to approve.
4. Respond to all review comments.
5. Merge only when CI passes and approvals are received.
6. Delete the feature branch after merging.
7. Deploy and monitor for the first 30 minutes (watch error rate, latency p95).

---

## Context Management During Development

| Signal | Action |
|--------|--------|
| The assistant starts forgetting earlier instructions | Write a short summary and start the next step from that summary |
| The same bad approach appears twice | Stop, restate the requirement, and restart from a fresh prompt |
| Switching from implementation to test writing | Start a fresh session with only the relevant files and commands |
| Context becomes cluttered | Summarize what is still true, then continue in a smaller context |
| Debugging session growing long | Start fresh session with minimal reproduction case |
