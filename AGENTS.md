# Engineering workflow

- Own the goal, design, integration, and acceptance checks in the main session. Handle small tasks directly. Remove obsolete pieces before adding a replacement.
- Consult `oracle` for contested designs, difficult correctness questions, or failures with an unclear cause. Give it the relevant constraints and ask for evidence that could change the decision.
- Use `scout` for bounded searches and `worker` for routine edits or checks with a defined outcome. Send the goal, file paths, and expected result in each brief. Use separate worktrees for parallel writers.
- Review delegated changes and run the relevant workflow against the actual result before reporting completion.
