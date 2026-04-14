# PR Explainer Template

**Document role:** Learning
**Format note:** When the RFC, workflows, or checklists require a PR explainer, use this file as the format. This file does not create the requirement on its own.

Create a new file under `docs/learn/prs/` named after the branch, ticket, or PR topic. The explainer is a teaching artifact and a review aid. It does not replace the authoritative source docs.

## Required Sections

1. Summary
   - One short paragraph describing the problem and the intended outcome.
2. Why this change exists now
   - What broke, what gap was found, or what phase of the roadmap this advances.
3. Source-of-truth impact
   - Which authoritative or reference docs had to change first.
   - Which routing docs or adapters were updated afterward.
4. Contracts or invariants touched
   - Name the relevant RFC contracts, rules, or workflow guarantees.
5. Verification
   - Exact commands, checks, or screenshots that prove the change works.
6. Risks and follow-ups
   - What is still not covered, and what should be checked next.
7. Evidence links
   - Point back to real files, plans, issues, or RFC sections.

## Skeleton

```md
# PR Explainer: <topic>

## Summary
<one paragraph>

## Why Now
<what changed or what forced this work>

## Source-of-Truth Impact
- Authoritative docs changed first: <files>
- Routing or adapter docs updated after: <files>

## Contracts and Rules Touched
- <contract, rule, or workflow>

## Verification
- <command>
- <command>

## Risks and Follow-Ups
- <remaining risk>

## Evidence
- <file or PR>
- <file or RFC section>
```

## Format Guardrails

- Capture rationale while the trade-offs are fresh.
- If the change is still branch-local, say so directly.
- Point back to the RFC, workflows, and checklists for the actual mandate.
