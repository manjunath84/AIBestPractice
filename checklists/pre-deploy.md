# Pre-Deploy Checklist

Run before deploying to any environment beyond local development.

## CI/CD Verification
- [ ] CI pipeline is green (all checks pass)
- [ ] No skipped tests
- [ ] No suppressed security warnings

## Migration Safety
- [ ] If there are new migrations, they have been reviewed with `playbooks/migration-check.md`
- [ ] Migrations are backwards compatible with the current deployed code version
- [ ] Deploy order: migrate database BEFORE deploying new code

## Secrets and Config
- [ ] All required environment variables are set in the target environment
- [ ] No secrets are in code, Docker images, or CI logs
- [ ] Run `playbooks/security-check.md` on any code changed since last deploy

## Dependency Audit
- [ ] Run `playbooks/dependency-audit.md` — no new HIGH or CRITICAL CVEs since last deploy

## Rollback Plan
- [ ] A rollback procedure exists (revert migration + redeploy previous version)
- [ ] The previous version's Docker image is accessible
- [ ] Database state can be restored if migration fails

## Post-Deploy Monitoring
- [ ] Watch error rate for 30 minutes after deploy (alert threshold: > 1% error rate)
- [ ] Watch p95 latency for 30 minutes (alert threshold: > 2x baseline)
- [ ] Confirm new endpoints appear in Swagger UI / health check passes
