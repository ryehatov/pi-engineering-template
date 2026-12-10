# Autonomous development

Use the requested outcome and the target project's specification to decide what should happen. Inspect the code, public interfaces, actual outputs, CI and open failures to establish what happens today. For an open-ended run, identify missing behavior and rank the work by impact and evidence. State the outcome in one sentence and run the first experiment. Resolve reversible decisions with evidence and continue independent work if one item is blocked.

Read the Poteto Mode router at the path in the global instructions. Follow the relevant playbook and read the leaf skills it invokes. Revisit routing when the task changes. List all installed skills, including principles and those outside the current playbook, with this command.

```sh
rg -H -m 1 '^description:' ~/.pi/agent/git/github.com/backnotprop/pstack/skills/*/SKILL.md
```

For an unfamiliar project, use `figure-it-out` and the Autonomous run playbook. Pi supplies the continuation. Use `show-me-your-work` to track the baseline, experiments, decisions and final evidence. Follow Feature or Prototype for new behavior, Bug fix for a reproduced failure, and the relevant review or shipping playbook at the end.

Verify each change at the public interface. Prefer structural constraints, types and lint for rules they can enforce. Turn a reproduced bug into a regression test and, where possible, a property covering the class of failures. Use `create-verification-skill` for missing executable coverage. Use `create-formal-verification-skill` for consequential invariants. For ordering or retries, use TLA+/TLC or a bounded state explorer in the project's language. State the bounds and assumptions, map model actions to implementation steps, exercise the relevant transitions and show that a deliberate fault is detected. Use runtime observations where failures depend on real workloads.

For performance, use Hillclimb and `benchmark-checklist`. Fix the inputs, expected outputs and amount of work before comparing baseline and candidate. For code reduction, use Refactoring. Apply the same counting rule to the entire production source tree at both revisions, including additions and deletions. Preserve readability and behavior. Keep gains that survive verification. For a required numerical threshold, include it in the acceptance check. For a stretch target, record the measured gain and the evidence for stopping.

Use `no-comments` before reviewing code and `unslop` on prose. Preserve required notices and technical rationale. Use `correct` for repeated corrections. Apply `no-prose` to accumulated agent instructions. Convert enforceable rules into checks, then evaluate the remaining text on real tasks using its blinded full, domain-only and minimal conditions. Record unavailable evaluation conditions.

Use the goal's verification command. The `/develop` preset uses `./scripts/verify` from the project root. Reuse the existing verifier or create a thin executable that runs the project's native CI checks and an acceptance check of the requested behavior. Use the same checks in CI where available. Fail on a missing prerequisite, an unexpectedly skipped required check or a behavioral regression. Run the baseline tests against the changed product and inspect changes to assertions, workloads and skip rules. Demonstrate that the acceptance check can fail. If the checker is defective, reproduce and verify that defect separately.

Finish edits and wait for workers and relevant CI results before calling `goal_complete`. The goal extension reruns the acceptance command. Use its failure output to continue. Report what passed, the measured changes, unmet objectives and the scope of any proof.
