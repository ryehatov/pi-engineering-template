---
name: pi-engineering
description: Lead implementation, debugging, refactoring and autonomous development in Pi with pstack and Ponytail.
disable-model-invocation: true
---

# Lead an engineering task in Pi

## Select the playbook

Read `~/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/SKILL.md` and the matching file in its `playbooks/` directory. Read applicable skills and principles at `../<name>/SKILL.md` relative to Poteto Mode. Use `setup-pstack` only for requested configuration changes.

Define the observable outcome and its acceptance check. A specific objective replaces the default scope. For an open goal, compare the specification with the public interface, tests and CI. Rank confirmed gaps by impact.

For unattended work, use `figure-it-out`, the Autonomous run playbook and `show-me-your-work`. Keep one log at `~/.local/state/pi/$PI_SESSION_ID/decisions.tsv`. Audit only the current `$PI_SESSION_FILE`. Report a missing transcript. Let the active goal drive continuation. On resume, recheck the working tree and last result.

## Delegate in Pi

The lead selects the work, owns the check and decides what to integrate. Use `pi-subagents` for pstack Tasks. If delegation is prohibited, perform the steps locally. Use the following Pi conventions in place of Cursor launch instructions.

Read `~/.agents/pstack-models.md`. Copy each complete `provider/model:level` value into `model`. Do not specify a separate thinking field or adjust the budget twice. If Pi rejects the model, inspect the available models and report any substitution.

| Assignment | Agent | Model entry |
| --- | --- | --- |
| Feature or refactoring | `poteto-agent` | `feature, refactoring` |
| Investigate or fix a defect | `poteto-agent` | `bug-fix` |
| Fix a measured bottleneck | `poteto-agent` | `perf-issue` |
| Implement one benchmark trial | `poteto-agent` | `hillclimb` |
| Design or prose | `poteto-agent` | `judgment and prose` |
| Mechanical edit | `worker` | `swarm workers` |
| Run a specified check or a Swarm slice | `delegate` | `swarm workers` |
| Arena or Eval | `delegate` per model | `arena runners` |
| Interrogate | `delegate` per model | `interrogate reviewers` |

Start each brief with this line.

```text
Read /home/agent/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/worker.md before anything else.
```

Include the absolute Poteto Mode path, goal, permitted files, relevant Ponytail instructions and acceptance check. For verification alone, forbid source edits and request the command, exit status and evidence.

Call `subagents_enable` if needed. Follow the Pi tool description for single and parallel calls. For `/develop`, set `async: false` for required work so that the goal waits for results. Inspect every required result before continuing.

Use `worktree: true` for parallel writers from a clean checkout. For Interrogate, give each reviewer an isolated copy of the same changes, including uncommitted files. Serialize edits if isolation is unavailable.

For specialists, omit `model` to use the Pi role default. Use `scout` for a scoped file search. Reserve `oracle` for conflicting evidence or unresolved causes after a targeted investigation. Send the failing check and prior findings. Use `options.context: "fresh"` for an independent diagnosis.

Both models use OpenAI. Report unavailable cross-vendor checks for Arena, Eval and the decision log. Leave required checks open.

## Implement and verify

1. Establish a baseline. Reproduce failures before a Bug fix. Use Feature for missing behavior. Pin current behavior before Refactoring.
2. Apply the active Ponytail mode across callers, tests and configuration. Choose the smallest change that meets the requirements. Preserve validation and error handling. For an approved interface change, migrate callers and remove obsolete paths.
3. Exercise the public interface. Distinguish a broken check from a product defect. Preserve counterexamples. Use the verification skills below as needed.
4. Use `no-comments` before code review. Obtain one read-only report from `comment-sicko`. Apply justified edits in the lead session. Keep notices, public contracts and valid `shortcut:` records for `ponytail-debt`. Use `technical-writing` and `unslop` for prose, `correct` for repeated mistakes and `no-prose` for accumulated instructions.
5. Use `ponytail-review` on the integrated diff. For a separate review, give `reviewer` the path to `/home/agent/.pi/agent/npm/node_modules/@dietrichgebert/ponytail/skills/ponytail-review/SKILL.md`. Supply both reviewers with the scoped diff, including committed changes. Reproduce findings, fix confirmed defects and rerun affected checks. On failure, select the playbook for the cause. On success, continue to the next unmet requirement.

| Need | No project skill yet | Existing skill has drifted |
| --- | --- | --- |
| Repeatable product check | `create-verification-skill` | `maintain-verification-skill` |
| Consequential invariant that tests cover poorly | `create-formal-verification-skill` | `maintain-formal-verification-skill` |

Reuse checks and models. Map model actions to implementation steps. Demonstrate fault detection and state assumptions and bounds. For ordering or retry properties, consider TLA+/TLC or a bounded project-native explorer.

For tuning, use Hillclimb and `benchmark-checklist`. Freeze inputs, expected outputs and work count. Repeat measurements and reject gains within noise. For code size, apply one counting rule to the production tree at both revisions. Include additions and deletions. Revert only your unsuccessful experiments. Enforce required thresholds in the check. Report stretch targets separately with measured gains and stopping evidence.

## Finish

Inspect child results and patches. Resolve failed tasks and required reviews. Run the project's required checks after integration. Check for weakened assertions, skipped tests or reduced workloads. Demonstrate that the acceptance check rejects a known failure. Report commands, results, gaps and coverage limits.

For an active goal, use its configured completion checks. For `/develop`, reuse or create an executable `./scripts/verify` in the target project. Run native CI checks and exercise the requested behavior. Fail on missing prerequisites, skipped checks, stale results or regressions. Wait for required CI. Give `goal_complete` evidence for each requirement. If verification fails, resume diagnosis without weakening the check.
