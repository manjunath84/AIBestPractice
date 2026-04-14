# Context Management Workflow

Claude Code's performance degrades as the context window fills. This guide tells you
when to compact, when to clear, and when to start a new session.

---

## The Core Principle

Context window is your most important resource. Protecting it is not optional — it directly
determines the quality of AI output. A full, cluttered context produces worse results than
a fresh session with a focused prompt.

---

## When to `/compact`

Compact (summarize + keep going) when:
- Context indicator reaches ~50% full
- You are in the middle of a multi-step task and don't want to lose progress
- You've just finished one sub-task and are starting the next

```
/compact Focus on [current task — e.g., "implementing the payment service, tests not yet written"]
```

Provide focus instructions so the compacted summary stays relevant.

**Do not compact when:**
- Context is full of failed attempts — start fresh instead
- You're starting a completely different task

---

## When to `/clear`

Clear (discard everything, start fresh) when:
- You're starting a different, unrelated task
- Claude has made the same mistake more than twice — context is polluted with bad approaches
- You've just compacted multiple times and performance is still degrading
- You're switching from planning to implementation (clean context for implementation)

After clearing, write a more specific prompt that incorporates what you learned.

---

## When to Start a New Claude Session

Start a new session when:
- The current task is complete — don't carry context between tasks
- You're implementing a different layer (e.g., moving from service to controller)
- A debugging session has grown long — start fresh with minimal reproduction case
- You want a second opinion on an approach

Use `claude --resume` to pick a recent session to continue, or `claude --continue` for the most recent.

---

## Session Strategy by Task Type

| Task | Session strategy |
|------|-----------------|
| Feature planning | Dedicated session; save plan to file; then fresh session for implementation |
| Implementation | One session per layer (domain → service → controller) |
| Debugging | One session per hypothesis; start fresh if stuck after 2 attempts |
| Code review | One session per PR; clear between PRs |
| Refactoring | One session per file; clear between files |
| Security review | Dedicated session; run `/security-check` |

---

## Subagents for Exploration

When you need to explore a large codebase, ALWAYS use a subagent for exploration
instead of exploring in your main session. This keeps the main context clean.

```
Use a subagent to investigate how authentication works in src/auth/ 
and summarize the session flow, token handling, and relevant files.
```

The subagent explores, reads files (consuming its own context), and returns a summary.
Your main session only receives the summary — not the 50 files it read to get there.

---

## CLAUDE.md Tuning for Context Efficiency

Every line in CLAUDE.md consumes context on every session. Regularly audit it:

1. Read through CLAUDE.md.
2. For each line, ask: "Would removing this cause Claude to make a mistake?"
3. If no: delete it or move it to a skills file (loaded on demand).
4. Target: root CLAUDE.md under 100 lines.

Convert task-specific instructions to skills (in `.claude/skills/`) so they are only
loaded when relevant, not on every session.
