# Context Management Workflow

Large working contexts degrade assistant quality. This guide tells you when to summarize, when to restart with a fresh prompt, and when to split work into smaller passes.

---

## The Core Principle

Context window is your most important resource. Protecting it is not optional — it directly
determines the quality of AI output. A full, cluttered context produces worse results than
a fresh session with a focused prompt.

---

## When to Summarize the Current State

Write a short summary when:
- You are in the middle of a multi-step task and do not want to lose progress
- You have just finished one sub-task and are starting the next
- Too much of the current conversation is no longer relevant

Capture:
- the current goal
- files already changed or inspected
- commands already run
- the next concrete step

**Do not keep summarizing forever.** If the context is full of failed attempts, restart with a fresh prompt instead.

---

## When to Start Fresh

Start a fresh session when:
- You're starting a different, unrelated task
- The same bad approach has appeared more than twice
- Multiple summaries have not improved accuracy
- You're switching from planning to implementation and need a clean execution context

When you restart, carry forward only:
- the requirement
- the current constraints
- the verified facts
- the next step

---

## When to Start a New Session

Start a new session when:
- The current task is complete — don't carry context between tasks
- You're implementing a different layer (e.g., moving from service to controller)
- A debugging session has grown long — start fresh with minimal reproduction case
- You want a second opinion on an approach

---

## Session Strategy by Task Type

| Task | Session strategy |
|------|-----------------|
| Feature planning | Dedicated session; save plan to file; then fresh session for implementation |
| Implementation | One session per layer (domain → service → controller) |
| Debugging | One session per hypothesis; start fresh if stuck after 2 attempts |
| Code review | One session per PR; restart between PRs |
| Refactoring | One session per file; restart between files |
| Security review | Dedicated session; use `playbooks/security-check.md` |

---

## Delegate Exploration When It Reduces Noise

When a task needs broad codebase exploration, split it from implementation work. The goal is to keep the implementation context focused.

Example:

```text
Investigate how authentication works in src/auth/ and return:
- the session flow
- token handling behavior
- the files that define the contract
```

The key pattern is simple: broad exploration returns a summary, while implementation works from the summary plus the few files that matter.

---

## Root Context Tuning

Every line in `AGENTS.md` consumes context on every session. Regularly audit it:

1. Read through `AGENTS.md`.
2. For each line, ask: "Would removing this cause repeated mistakes?"
3. If no: delete it or move it to a rule, playbook, or workflow.
4. Target: the root file stays short and load-bearing.

Convert task-specific instructions to playbooks so they are read only when relevant, not on every task.
