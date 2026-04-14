# Migration Check Playbook

Use this playbook before applying a schema migration.

## Relevant References
- `rules/database.md`

## Backwards Compatibility
- Check for new NOT NULL columns without defaults.
- Check for destructive column or table removals.
- Treat renames as expand/contract changes, not one-step edits.

## Data Safety
- Review every `UPDATE` or backfill query carefully.
- Verify the row count you expect to touch.
- Ensure there is a recovery plan for destructive operations.

## Performance
- Avoid blocking index creation on large tables.
- Treat column type changes on large tables as full rewrites unless proven otherwise.

## Rollback
- Record how to back out the change.
- Test rollback or compensating steps where possible.

## Minimum Output
- blockers
- warnings
- commands used for validation
