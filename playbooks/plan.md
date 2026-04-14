# Planning Playbook

Use this playbook before starting any feature or bug fix. It is the plan format used when the RFC classifies a change as non-trivial.

## Relevant References
- `AGENTS.md`
- `rules/general.md`
- `rules/api-design.md`
- the language and framework rule files for the area you are touching

## Steps
1. Restate the requirement in your own words.
2. Explore the codebase:
   - files likely to change
   - existing utilities or patterns to reuse
   - related tests that reveal expected behavior
   - rule files and playbooks that constrain the work
3. Identify affected layers:
   - controller or router
   - service
   - repository
   - domain model
   - migration
   - tests
4. Draft a written plan. Save it to `docs/plans/[feature-name].md`.
5. Include:
   - goal
   - files to change
   - new files needed
   - source-of-truth docs that must change first
   - migration impact
   - test plan
   - verification commands or screenshots
   - definition of done
6. If the change affects generators, adapters, support claims, workflows, or other source-of-truth docs, list the update order explicitly: authoritative source first, routing and adapters second.
7. Review the plan before writing implementation code.

## A Good Definition of Done
- All relevant tests pass
- Verification steps are explicit and runnable
- Security and API rules still hold
- Schema changes are backwards compatible
