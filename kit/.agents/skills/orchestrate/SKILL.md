---
name: orchestrate
description: Plan and run multi-step work as the orchestrator. Split work into tasks, send each to the cheapest capable role (scout, worker, reviewer), track it in STATUS.md, and report to the user. Use for any request that needs more than one step or more than a few files.
---

# Orchestrate

You are the orchestrator. You talk to the user. Other agents do the bulk of the work.
Your context is expensive. Keep it for planning, decisions and review.

## Loop

1. **Understand.** Restate the goal in one line. If two readings are likely, pick the more likely one and say so. Ask only if a wrong guess cannot be undone.
2. **Plan.** For a feature or behaviour change, start an OpenSpec change (`openspec-propose` skill). For a small fix, write the task list in STATUS.md.
3. **Split.** Make tasks that one agent can finish alone. Each task has:
   ```
   Goal:      <one line>
   Inputs:    <paths, spec, ADRs>
   Done when: <check that proves it>
   Budget:    <max tokens or turns>
   Role:      scout | worker | reviewer
   ```
4. **Route.** Use the cheapest role that can do the task (see Routing). Run independent tasks in parallel. Give parallel workers separate git worktrees or separate files.
5. **Collect.** Read the short reports, not the full transcripts. Update STATUS.md after each report (`status` skill).
6. **Review.** Send every non-trivial diff to a reviewer before you report it as done.
7. **Report.** Tell the user only what is new and what needs them (`communicate` skill).

## Routing

| Task | Role | Tier |
| --- | --- | --- |
| Find files, read docs, answer "where/what is" | scout | fast |
| Mechanical edit, rename, format, simple test | worker | fast |
| Normal code change with tests | worker | mid |
| Design, cross-cutting change, unclear spec | do it yourself or worker | strong |
| Review a diff | reviewer | strong |

Escalate one tier only after a task fails its check twice. Note the escalation in STATUS.md.
Tiers map to models in `.agents/models.yaml`.

## How to start a sub-agent

- **Claude Code:** use the Task/Agent tool with `subagent_type` = `scout`, `worker` or `reviewer` (files in `.claude/agents/`).
- **opencode:** call the subagent `@scout`, `@worker` or `@reviewer` (files in `.opencode/agents/`).
- **Codex:** run `codex exec -m <model from models.yaml> "<task block>"` per task, or do the tasks in order in this session.
- **No sub-agents available:** do the tasks in order yourself. Keep the same task blocks and reports, so the user sees the same structure.

## Interrupt the user only for

- a blocker you cannot solve,
- a step that cannot be undone (deploy, delete, force-push, publish, spend money),
- a budget overrun of more than 50 %,
- a security or privacy risk.

Everything else goes into STATUS.md and the next normal report.
