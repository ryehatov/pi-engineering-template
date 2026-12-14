---
name: pi-engineering
description: Lead a change in Pi with pstack and Ponytail. Use for implementation, debugging, refactoring and autonomous development goals.
disable-model-invocation: true
---

# Lead an engineering task in Pi

## Choose the work

Read `~/.agents/pstack-models.md` and `~/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/SKILL.md`. Open the matching file in `poteto-mode/playbooks/`. Read each applicable skill or principle at `../<name>/SKILL.md` relative to Poteto Mode, even when Pi omits it from the catalog. Reserve `setup-pstack` for requested configuration changes.

Define the observable outcome. For an open-ended goal, compare the specification with the public interface, tests and CI. Rank confirmed gaps by impact. A specific objective replaces the default scope.

For unattended work, use `figure-it-out`, the Autonomous run playbook and one `show-me-your-work` log outside the checkout. Use `~/.local/state/pi/$PI_SESSION_ID/decisions.tsv` for the baseline and decisions. Audit only the current `$PI_SESSION_FILE`. If unavailable, report the gap. Let the active goal drive continuation. On resume, recheck the working tree and last result.

## Run each change

1. Establish a baseline. Reproduce failures before a Bug fix. Use Feature for missing behavior. Pin current behavior before Refactoring.
2. Apply the active Ponytail mode across affected callers, tests and configuration. Keep validation, error handling and public contracts. Choose the smallest change that meets the acceptance criteria.
3. Exercise the public interface. Use the verification skills below as needed. Diagnose a broken check separately from a product defect. Preserve counterexamples.
4. Before code review, use `no-comments`. Request a read-only `comment-sicko` report on the diff. Apply justified edits yourself. Keep required notices, public contracts and valid `shortcut:` records for `ponytail-debt`. Use `technical-writing` and `unslop` for prose, `correct` for repeated mistakes and `no-prose` for accumulated agent instructions.
5. Review the integrated diff with `ponytail-review`. Reproduce findings and fix confirmed defects in scope. Rerun affected checks after each fix. On failure, select the playbook for the cause. On success, continue to the next unmet requirement.

| Need | No project skill yet | Existing skill has drifted |
| --- | --- | --- |
| Repeatable product check | `create-verification-skill` | `maintain-verification-skill` |
| Consequential invariant that tests cover poorly | `create-formal-verification-skill` | `maintain-formal-verification-skill` |

Reuse existing checks and models. Map model actions to implementation steps, demonstrate fault detection and state the assumptions and bounds. For ordering or retry properties, consider TLA+/TLC or a bounded project-native explorer.

For tuning, use Hillclimb and `benchmark-checklist`. Freeze inputs, expected outputs and work count. Repeat measurements and reject gains within noise. For code size, apply one counting rule to the entire production tree at both revisions. Include additions and deletions. Revert only your unsuccessful experiments. Enforce required thresholds in the check. Report stretch targets separately with measured gains and stopping evidence.

## Delegate in Pi

The lead selects the pstack playbook, defines the acceptance check and decides what to integrate. Use `pi-subagents` to execute each pstack Task. If delegation is prohibited, do the work in the lead session. Call `subagents_enable` if needed.

Read `~/.agents/pstack-models.md`. For each row below, pass the complete `provider/model:level` value in the top-level `model` field of `subagent`. Pi ignores a separate `thinking` field on dispatch. Use the listed level without a second budget adjustment. If Pi rejects the model, check `subagent({ action: "models" })` and disclose any substitution.

| Assignment | Pi agent | Model entry |
| --- | --- | --- |
| Feature or refactoring | `poteto-agent` | `feature, refactoring` |
| Investigate or fix a defect | `poteto-agent` | `bug-fix` |
| Fix a measured bottleneck | `poteto-agent` | `perf-issue` |
| Implement one benchmark trial | `poteto-agent` | `hillclimb` |
| Design or prose | `poteto-agent` | `judgment and prose` |
| Mechanical edit or verification | `worker` | `swarm workers` |
| Swarm | `delegate` per slice | `swarm workers` |
| Arena or Eval | `delegate` per model | `arena runners` |
| Interrogate | `delegate` per model | `interrogate reviewers` |

Begin each brief with this line.

```text
Read /home/agent/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/worker.md before anything else.
```

Include the absolute Poteto Mode path, goal, scope, permissions and acceptance check. Give each parallel writer a separate output. Use `worktree: true` for parallel edits from a clean checkout. For Interrogate, give each runner the same scoped changes, including uncommitted files, in isolation. Serialize writes if isolation is unavailable. Both models use OpenAI. Skip the cross-vendor judge, disclose the gap and leave any required cross-vendor check open.

For specialist steps, omit `model` to use the Pi role setting. Use `scout` for local searches and `comment-sicko` for `no-comments`. Give a fresh `reviewer` the diff and `/home/agent/.pi/agent/npm/node_modules/@dietrichgebert/ponytail/skills/ponytail-review/SKILL.md` when a separate review is needed.

If verification fails, return the evidence to the lead. Use the result to select the next diagnostic step. Reserve `oracle` for conflicting evidence or a cause that remains unclear after a targeted investigation. Supply the failing check and prior findings. Use `options.context: "fresh"` for an independent diagnosis. The lead decides which fix to apply. Inspect and integrate the diff before the final check.

## Finish

Run the project's required checks. Inspect changes to assertions, skip rules and workloads. Demonstrate that the acceptance check rejects a known failure. Report commands, results, remaining gaps and coverage limits.

For an active goal, use its configured completion checks. For `/develop`, reuse or create an executable `./scripts/verify` in the target project. Run native CI checks and exercise the requested behavior. Fail on missing prerequisites, skipped required checks, stale results or regressions. Wait for workers and required CI. Give `goal_complete` evidence for each requirement before it ends the run. If verification fails, resume diagnosis without weakening the check.
