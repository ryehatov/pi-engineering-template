---
description: Develop a change with pstack's Poteto Mode
argument-hint: "<goal and acceptance check>"
---

Read `/home/agent/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/SKILL.md` and `~/.agents/pstack-models.md`. Apply the matching playbook to the task below. Keep its checklist in the parent conversation.

Use Pi's `subagent` tool for pstack's `Task` calls. Activate it with `subagents_enable` if needed. Use `scout` or `researcher` for investigation, `worker` for edits, `reviewer` for diff review, and `oracle` for judgment that requires running checks. Give an independent oracle review fresh context (`options.context: "fresh"`). Pass the configured playbook model when one applies. Give each delegate the required absolute `worker.md` and Poteto Mode skill paths. Set `worktree: true` in the `parallel` workflow to isolate concurrent writers and use their handoff patches to compare changes.

Be empirical. Reproduce a bug or measure a performance baseline before editing. After the change, exercise the real entry point using the same input or workload and report the observed result. Start with the project's existing checks and drivers.

For GitHub PR watcher steps, use `gh pr view` and `gh pr checks`. For periodic checks, use `scheduler_create` and `scheduler_delete` when the optional loop extension is loaded.

$ARGUMENTS
