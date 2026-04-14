# Planning Playbook

Use this playbook before starting any feature or bug fix.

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
4. Draft a written plan. Save it somewhere stable such as `docs/plans/[feature-name].md` if the repo uses plan documents.
5. Include:
   - goal
   - files to change
   - new files needed
   - migration impact
   - test plan
   - definition of done
6. Review the plan before writing implementation code.

## A Good Definition of Done
- All relevant tests pass
- Verification steps are explicit and runnable
- Security and API rules still hold
- Schema changes are backwards compatible
