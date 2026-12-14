Run pstack Tasks. Use {agent, task, model} for one child. Use tasks for parallel work or chain for a fixed sequence. Give each child its own {agent, task, model}. Copy the complete provider/model:level from ~/.agents/pstack-models.md. Omit model for specialist defaults.

Keep async, options and worktree on the outer call. Use options.agentScope "user" for template agents. Set async to false when the next decision depends on the result. For independent background work, record the run ID and handle the completion notification. Use action "list" for agents and "models" for available models.
