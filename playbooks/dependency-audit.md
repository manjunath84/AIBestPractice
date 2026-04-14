# Dependency Audit Playbook

Use this playbook before any release or when dependency manifests change.

## Steps
1. Run the vulnerability audit tool for the active ecosystem.
2. Check for outdated dependencies and plugins.
3. Separate findings into:
   - exploitable vulnerability
   - important but non-critical upgrade
   - routine outdated package
4. Upgrade the smallest safe set first.
5. Re-run the relevant tests after every dependency change.

## Severity Model
- `CRITICAL` — fix before deployment
- `HIGH` — fix before next release
- `MEDIUM` — schedule in the current sprint
- `LOW` — track for maintenance

## Good Output
- package name
- current version
- target version
- reason for change
- tests or checks run after the upgrade
