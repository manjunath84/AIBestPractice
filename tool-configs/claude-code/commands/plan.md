---
name: plan
description: Structured task breakdown before coding. Use before starting any feature or bug fix.
allowed-tools: Read, Glob, Grep, Bash
---

# /plan — Structured Implementation Planning

Before writing any code, create a detailed implementation plan. This command prevents the
"solved the wrong problem" failure mode.

## Steps

1. **Read the requirement.** Restate in your own words what needs to be built or fixed. If unclear, ask the user before proceeding.

2. **Explore the codebase.** Find:
   - Files that will need to change
   - Existing utilities or patterns that should be reused
   - Related tests that reveal expected behavior
   - Any `AGENTS.md`, rule files, or playbooks relevant to this domain

3. **Identify the layer(s) affected.**
   - Controller / router
   - Service
   - Repository
   - Domain model
   - Migration
   - Tests

4. **Draft the plan.** Write to `docs/plans/[feature-name].md` with:
   - goal
   - files to change
   - new files needed
   - migration impact
   - test plan
   - definition of done

5. **Present the plan** to the user before implementation.

6. **Verify the plan is approved** before proceeding.
