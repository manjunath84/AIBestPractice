# Pre-PR Checklist

Run before opening a pull request. Takes 5–10 minutes.

## Tests
- [ ] Full test suite passes: `./mvnw verify` or `uv run pytest`
- [ ] Coverage did not decrease (check CI coverage report)
- [ ] Unhappy paths are tested (at least one failure/error case per new method)
- [ ] Integration tests use real DB (Testcontainers), not H2/SQLite

## Code Review (self-review)
- [ ] Read every line of your own diff
- [ ] Run `/review` on the diff
- [ ] No BLOCKER findings unresolved
- [ ] Architecture respected: no business logic in controllers, no DB access in controllers

## PR Quality
- [ ] PR description explains *what* changed and *why* (not a list of commits)
- [ ] PR is under 400 lines changed (excluding migrations and generated files)
- [ ] PR is linked to a ticket/issue
- [ ] PR has a descriptive title: `feat(module): short description`

## Security
- [ ] Run `/security-check` on any code touching user input or authentication
- [ ] No secrets in code or config
- [ ] Error responses don't leak stack traces or internal details

## Database
- [ ] If a migration is included, run `/migration-check` on it
- [ ] Migration is backwards compatible
- [ ] Migration has a rollback

## API
- [ ] New endpoints return correct HTTP status codes (201 for create, 204 for delete)
- [ ] Response bodies follow the `{ "data": {...} }` wrapper convention
- [ ] Validation errors return `400` with field-level details
