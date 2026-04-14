---
name: plan
description: Structured task breakdown before coding. Use before starting any feature or bug fix.
allowed-tools: Read, Glob, Grep, Bash
---

# /plan — Structured Implementation Planning

Before writing any code, create a detailed implementation plan. This command prevents the
"solved the wrong problem" failure mode.

## Steps

1. **Read the requirement.** Restate in your own words what needs to be built or fixed. If unclear, use AskUserQuestion to clarify before proceeding.

2. **Explore the codebase.** Find:
   - Files that will need to change (search by keyword, class name, or route path)
   - Existing utilities or patterns that should be reused
   - Related tests that reveal expected behavior
   - Any CLAUDE.md or rule files relevant to this domain

3. **Identify the layer(s) affected.**
   - Controller / router (HTTP mapping)
   - Service (business logic)
   - Repository (data access)
   - Domain model (entity, schema)
   - Migration (if schema changes)
   - Tests (unit and/or integration)

4. **Draft the plan.** Write to `docs/plans/[feature-name].md` with:
   ```
   ## Goal
   [One sentence]
   
   ## Files to change
   - path/to/file.java — [what changes and why]
   
   ## New files needed
   - path/to/new/file.java — [what it does]
   
   ## Migration needed?
   - [Yes/No. If yes: describe the schema change and backward-compatibility approach]
   
   ## Test plan
   - Unit: [what to unit-test]
   - Integration: [what to integration-test]
   
   ## Definition of done
   - [ ] All tests pass
   - [ ] No new security warnings
   - [ ] API contract matches rules/api-design.md
   ```

5. **Present the plan** to the user before writing any implementation code.

6. **Verify the plan is approved** before proceeding.
