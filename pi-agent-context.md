# Development in the current project

When leading an engineering task, use the workflow the user requests. By default, read `~/.pi/agent/git/github.com/backnotprop/pstack/skills/poteto-mode/SKILL.md` and follow its playbook. Keep publication within the user's requested scope. For delegated work, follow the parent's brief and acceptance criteria.

For `/develop` or an active `/goal`, read `~/.pi/agent/autonomous-development.md` before planning the work. Apply pstack to the current project. At each new phase, select skills by their installed descriptions and the playbook. Open the relevant instructions, including skills named by the user. Reserve `setup-pstack` for requests to change the model or budget configuration.

For a change, start with the outcome the user can observe. Run the project's checks and exercise its affected public interface. Keep new checks in the project and use the same command locally and in CI where available. Reproduce a bug before fixing it and rerun that case afterward. For performance changes, verify the output and amount of work against the baseline. Report the command, observed result, and any remaining gap.

Read the corresponding `SKILL.md` from the same installed `skills/` directory when these cases arise.

- `create-verification-skill` when the project lacks a repeatable way to exercise the affected behavior.
- `create-formal-verification-skill` for a consequential property that tests cover poorly. Use TLA+/TLC for event ordering, or a simpler project-native check when it covers the stated scope. Map the property to the implementation, show that a deliberate fault is detected, and report the bounds.
- `correct` when a mistake recurs. Use `no-prose` when agent instructions accumulate. Replace enforceable guidance with checks and evaluate the remaining guidance on real tasks.
