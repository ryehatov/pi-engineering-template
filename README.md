# Pi engineering template

Run [Pi](https://pi.dev/) and [pstack](https://github.com/backnotprop/pstack) in a Docker Sandbox with a ChatGPT Pro or Business account.

## Build and start

Install Docker Sandboxes and a Docker engine with BuildKit. Run these commands from the template checkout. [Docker Sandboxes installation](https://docs.docker.com/ai/sandboxes/install/).

```sh
image="local/pi-engineering:$(git rev-parse --short HEAD)"
docker build -t "$image" .
docker image save -o pi-engineering.tar "$image"
sbx template load pi-engineering.tar
sbx run --name pi-my-project --pull never --template "$image" shell /path/to/project
```

After a template update, rebuild and load the image. Choose an unused sandbox name to start from the new image. Use `sbx ls` to find existing sandboxes. `sbx run --name NAME` reattaches to an existing sandbox with its original environment and saved OAuth profiles.

Start Pi in a fresh sandbox with the OpenAI Codex (legacy) provider selected explicitly.

```sh
env -u OPENAI_API_KEY pi --provider openai-codex --model gpt-6.2-sol
```

## Python with micromamba

Build `pstack-micromamba` using the same commands as above. It adds micromamba 2.10.0 and uses the legacy root prefix `/home/agent/.local/share/mamba` for environments and package caches.

Inside the sandbox, create a project environment and run Python in it.

```sh
micromamba create -y -n dev -c conda-forge python
micromamba run -n dev python --version
```

If the project provides an `environment.yml`, create the environment with `micromamba create -y -n dev -f environment.yml`. To run Pi inside the environment, prefix its launch command with `micromamba run -n dev`. For an interactive Bash session, use `eval "$(micromamba shell hook --shell bash)"` and then `micromamba activate dev`. [Micromamba user guide](https://mamba.readthedocs.io/en/latest/user_guide/micromamba.html)

To bring the latest template changes into this branch, run the following from `pstack-micromamba`, then rebuild the image.

```sh
git fetch origin
git merge origin/main
```

For a micromamba release update, change the official image tag and digest together on the Dockerfile's `COPY` line.

## Use two ChatGPT accounts

In Pi, run `/accounts`, choose **OAuth login → OpenAI Codex (legacy)**, and save the ChatGPT Pro account as `pro` and the ChatGPT Business account as `business`. If the browser cannot reach the sandbox callback, paste the full redirect URL into the login prompt. Store the two OAuth profiles in the sandbox's Pi home. [pi-accounts documentation](https://pi.dev/packages/@narumitw/pi-accounts).

```sh
profile=pro
env -u OPENAI_API_KEY PI_ACCOUNT="$profile" pi --provider openai-codex --model gpt-6.2-sol \
  --session-dir "$HOME/.pi/agent/sessions-by-account/$profile$(pwd -P)"
```

From the project directory, set `profile` to `pro` or `business`. The session directory includes the profile and project path. `PI_ACCOUNT` pins the account for the process, including child sessions, and takes precedence over saved selections on resume. The footer displays `PI_ACCOUNT` for a pinned session and shows named selections made through `/accounts`. A switch through `/accounts` applies only to the current session. Use the pinned launch for delegated work. To resume an older session from the default location, pass `--session FILE` with its original profile.

When using the account-specific session directory above, give `/skill:recall` that directory. For a transcript audit with `/skill:show-me-your-work`, give it the current file path from `/session`.

To check access, run a short request with each model under the chosen account. Replace `pro` with `business` to check the other account. Each request uses plan quota.

```sh
for model in gpt-6.2-sol gpt-6.2-astra gpt-6-luna; do
  env -u OPENAI_API_KEY PI_ACCOUNT=pro pi --print --no-session --no-tools \
    --model "openai-codex/$model" 'Reply with OK.'
done
```

## Develop with pstack

Open Pi in the project directory and describe what should change. Pi loads the image's global `AGENTS.md` alongside the project's instructions. It directs the lead agent to use Poteto Mode for engineering tasks, including requests written in plain language.

```text
Fix duplicate notifications after retry. Send the same notification twice with the same request ID and verify that the recipient sees it once.
```

pstack selects the playbook and reads the role assignments from `~/.agents/pstack-models.md`. The agent uses the current project's checks. When a check is missing, it adds one to that project so you and CI can rerun it. For example, a retry test can drop the first response after delivery, retry the request, and count deliveries. You can still select any skill explicitly. [Poteto Mode guide](https://github.com/backnotprop/pstack/blob/16c0dd4f8ba0b3a56e73216298948df6950f2d55/docs/guide/02-poteto-mode.md) · [Verification guide](https://github.com/backnotprop/pstack/blob/16c0dd4f8ba0b3a56e73216298948df6950f2d55/docs/guide/06-verify-and-ship.md)

In Pi, pstack's `Task` steps use `pi-subagents`. For parallel edits, start from a clean Git checkout and use the `parallel` workflow with `worktree: true`. For an independent review that runs commands, request an `oracle` with fresh context. [pi-subagents tool reference](https://github.com/nicobailon/pi-subagents/blob/main/docs/tool-reference.md)

### Autonomous development

Start Pi in the target project and enter `/develop`. Pi inspects the project's specification, code, public behavior and existing checks. It implements missing behavior that follows from the specification, fixes failures, and tests opportunities to improve performance and reduce code size. Give the command an objective to build a specific feature.

```text
/develop Add resumable imports. After interruption, the public CLI must resume and import each record exactly once.
```

The command starts pi-verified-goal in the current Pi session. pstack routes each phase to its installed playbooks and skills. Pi continues across replies while the session is running. The goal extension runs `./scripts/verify` in the project at completion. Failure returns the output to the agent to continue work. If the entry point is missing, the agent creates it around the native checks and an acceptance test of the real product. The scope of those checks determines what a pass establishes. [Development workflow](autonomous-development.md) · [pi-verified-goal](https://www.npmjs.com/package/pi-verified-goal/v/0.2.0)

Use the native command to choose an existing check or set a budget, for example `/goal --no-audit --verify "npm test" --time 2h --tokens 500k Add resumable imports`. The preset uses executable verification and the current account. Use `/goal status`, `/goal pause` and `/goal resume` to manage the run. Upstream defaults are 30 automatic continuations and a pause after five consecutive continuations without a workspace change in Git. The verifier receives a termination signal after 30 minutes. For longer tests, run the full job and have the acceptance command validate its successful result against the current revision, working tree and inputs. Interrupted, stale and incomplete results must fail.

### Individual skills

| Task | Pi command |
| --- | --- |
| Trace behavior or find the reason for a past change | `/skill:how`, `/skill:why` |
| Reproduce a bug with a test or validate a measured change | `/skill:tdd`, `/skill:benchmark-checklist` |
| Set up or update a reusable check of the running app | `/skill:create-verification-skill`, `/skill:maintain-verification-skill` |
| Model a state machine or set up project-specific verification | `/skill:statechart`, `/skill:create-formal-verification-skill` |
| Resolve unclear requirements or domain terms | `/skill:grill-with-docs`, `/skill:grilling`, `/skill:domain-modeling` |
| Fix a recurring mistake or keep a lesson that will help later work | `/skill:correct`, `/skill:retro`, `/skill:writing-for-agents` |
| Define a repeatable workflow or run a bounded review and fix cycle | `/skill:loop-me`, `/review-loop` |

`/skill:statechart` can run TLA+ checks with the bundled TLC 1.7.4. For Lean proofs, use Lean v4.34.1 as required by the pinned skill. To load a repository-local skill you have reviewed, start Pi with `--approve` for that project.

Run the check once before putting it on a timer. For recurring checks, add `-e npm:@getpie/pi-loop@0.0.7` to the same Pi launch command. The first load downloads the extension. Give `/loop` an interval, a check, and a stop condition. For longer unattended work, use `/skill:show-me-your-work` to keep an evidence trail.

```text
/loop 5m Run the focused tests and report the result. Delete this loop when the tests pass.
```

Use `/loops` to pause or remove a check. Resume with the same `-e` option to restore its schedule. Checks run while the Pi session is open. [pi-loop documentation](https://pi.dev/packages/@getpie/pi-loop)

pstack's GitHub PR watcher requires Bun. For a CI status check in the sandbox, use `gh pr checks`. [GitHub CLI documentation](https://cli.github.com/manual/gh_pr_checks)

## Configuration

| Component | Default behavior |
| --- | --- |
| Pi 1.10.0 | The main session defaults to GPT-6.2 Sol at `xhigh`. Pi uses its [built-in context compaction](https://github.com/earendil-works/pi/blob/v1.10.0/packages/coding-agent/docs/compaction.md). Project package trust and idle cache warming are disabled. |
| pi-accounts | Saves both OpenAI Codex (legacy) OAuth profiles and exposes account status in the footer. |
| pi-subagents | Delegation keeps the main session on its selected model. Scout, worker, and researcher use Luna. Oracle, reviewer, and evidence auditor use Astra. Oracle uses the parent conversation. Research and evidence-audit children have direct Web tools. Use `/parallel-research`, `/parallel-review`, or `/review-loop` to start a workflow. |
| pi-web-access | Exposes Web tools on demand through Code Mode. Search uses Luna, URL fetch uses direct HTTP, and optional summaries use Sol. |
| Ponytail | Applies the upstream `full` policy in the main session and worker sessions by default. Use `/ponytail` to change the main session mode and `/skill:ponytail-review` or `/skill:ponytail-audit` for a focused review. |
| pi-fff | Provides indexed `fffind`, `ffgrep`, and `@` completion. FFF skips indexing at the home-directory root and skips symlink targets. Use Pi's `find` and `grep` for exact scoped searches. |
| pi-context-view | `/context usage` shows the breakdown. After the first request, `/context injections` shows the effective prompt and tool definitions. |
| pi-btw | `/btw` opens a side conversation with Luna at `medium`. The side pane keeps the main session in view on wide terminals. |
| pi-powerline-footer | Shows account status, branch, context, and cache-hit rates for the session and last request. Git polling checks the branch only. |
| pstack | Poteto Mode is the default workflow for development. Playbooks and task-specific skills load on demand. |

The image uses the Docker-enabled `sbx/shell-docker-image` base and Node.js 26.14.0. The Dockerfile pins both image digests and the TLC checksum. `settings.json` pins the npm packages and the Git revisions for pstack and Matt Pocock's skills.
