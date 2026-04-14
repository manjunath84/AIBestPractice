# Universal Context Bootstrap

**Document role:** Reference
**Policy source:** `docs/rfcs/0001-portable-core-tool-adapters.md`

This document defines how AIBestPractice delivers the same basic project context across IDEs and CLIs without creating a second source of truth.

## Goal

When the same project is opened in any supported IDE or CLI, the tool should reach the same minimum context payload through one of these paths:

1. Native root discovery
2. Thin adapter shim
3. One documented bootstrap workaround

`AGENTS.md` remains the only authored root contract in every case. This document explains the loading model; it does not define support policy independently from the RFC.

## Minimum Context Payload

Every supported loading path must expose the same basics on first use:

- project overview from `AGENTS.md`
- relevant files under `rules/`
- available `playbooks/`
- relevant `workflows/` and `checklists/`
- verification expectations before work is declared done

The delivery format may change by tool. The payload must not.

## Loading Tiers

### Tier 1: Native Root Discovery

Use this tier when the tool can consume `AGENTS.md` directly from the project root.

Requirements:

- no duplicated root instructions
- no extra generated shim required
- the tool must still be able to reach `rules/` and `playbooks/`

### Tier 2: Thin Adapter Shim

Use this tier when the tool needs a tool-specific file or config to auto-load project context.

Requirements:

- generate one small adapter file or config under `tool-configs/<tool>/`
- point back to `AGENTS.md`, `rules/`, and `playbooks/`
- do not copy procedural content into the shim

### Tier 3: Bootstrap Workaround

Use this tier only when the tool does not have a reliable repo-level auto-discovery contract.

Requirements:

- the workaround must be one small documented step
- the step must load the canonical context, not a forked summary
- the workaround must remain valid from a clean checkout

## Repo-Owned Bootstrap Convention

The repo uses this order of preference:

1. native root discovery
2. thin adapter shim
3. one-step bootstrap workaround

Do not add a new `--tool` target until the tool can be represented as tier 1 or tier 2.

If a tool only qualifies for tier 3, document the workaround first and keep it out of `scripts/apply.sh --tool`.

## One-Step Bootstrap Prompt

For tools without a first-class adapter, use this exact bootstrap step:

```text
Read AGENTS.md first. Treat it as the canonical project contract. Then read the relevant files under rules/ and playbooks/ for the current task before making changes.
```

This prompt is a delivery mechanism only. It must never become a second instruction source.

## Evaluation Checklist

Before adding a new tool to `tool-configs/` or `scripts/apply.sh --tool`, answer all of these:

- How does the tool discover repo instructions?
- Can it consume a canonical root file directly?
- Does it need generated config files?
- Does it have command, rules, or hook equivalents?
- Can the repo support it without duplicating canonical prose?

Record the answers in `docs/tool-decisions/<tool>.md` using the repo template before claiming first-class support.

If any answer is unknown, keep the tool in the workaround or evaluation bucket.
