# Senior Agentic Engineer Review

Use this as an opt-in review lens for autonomous or semi-autonomous changes.

## What This Review Checks
- Is the task broken into a clear plan-execute-verify loop?
- Are acceptance criteria machine-checkable?
- Can the agent recover from a failed test, lint error, or migration check without guessing?
- Are cold-start assumptions explicit?
- Is state handoff between runs documented?

## Review Questions
1. Could another agent start from the current notes and continue without hidden context?
2. Does every major step have an observable success signal?
3. Are failure paths bounded, or can the agent thrash indefinitely?
4. Does the change rely on human judgment where a command, assertion, or file diff should exist instead?
5. Are cleanup steps and rollback paths explicit?

## Minimum Evidence
- plan document or execution checklist
- commands used to verify the result
- summary of any failed attempts and how the plan was corrected
- handoff notes for the next run if work is incomplete
