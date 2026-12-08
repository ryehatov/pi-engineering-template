# Pi engineering template

A Docker Sandbox image for [Pi](https://pi.dev/) with ChatGPT Pro, [pstack](https://github.com/backnotprop/pstack), and [SoL-Pi v2](https://github.com/NVlabs/SoL-Pi/tree/sol-pi-v2-exp/v2/pi).

## Build and start

Install Docker Sandboxes and a Docker engine with BuildKit. Run these commands from the template checkout. [Docker Sandboxes installation](https://docs.docker.com/ai/sandboxes/install/).

```sh
image="local/pi-engineering:$(git rev-parse --short HEAD)"
docker build -t "$image" .
docker image save -o pi-engineering.tar "$image"
sbx template load pi-engineering.tar
sbx run --new --pull never --template "$image" shell /path/to/project
```

Use `sbx ls` to locate an existing sandbox and `sbx run --name NAME` to reattach with its saved OAuth profiles.

Start Pi in a fresh sandbox with the OpenAI model selected explicitly.

```sh
env -u OPENAI_API_KEY pi --provider openai --model gpt-6.2-sol
```

## Use two ChatGPT accounts

In Pi, run `/accounts`, choose **OAuth login → OpenAI**, and save each ChatGPT account with a distinct name. If the browser cannot reach the sandbox callback, paste the full redirect URL into the login prompt. Store the two OAuth profiles in the sandbox's Pi home. [pi-accounts documentation](https://pi.dev/packages/@narumitw/pi-accounts).

```sh
profile=work
env -u OPENAI_API_KEY PI_ACCOUNT="$profile" pi --provider openai --model gpt-6.2-sol \
  --session-dir "$HOME/.pi/agent/sessions-by-account/$profile$(pwd -P)"
```

From the project directory, set `profile` to either saved name. The session directory includes the profile and project path. `PI_ACCOUNT` pins the account for the process, including child sessions, and takes precedence over saved selections on resume. The footer displays `PI_ACCOUNT` for a pinned session and shows named selections made through `/accounts`. A switch through `/accounts` applies only to the current session. Use the pinned launch for delegated work. To resume an older session from the default location, pass `--session FILE` with its original profile.

To check access, run a short request with each model under the chosen account. Each request uses plan quota.

```sh
for model in gpt-6.2-sol gpt-6.2-astra gpt-6-luna; do
  env -u OPENAI_API_KEY PI_ACCOUNT=work pi --print --no-session --no-tools \
    --model "openai/$model" 'Reply with OK.'
done
```

## Develop with pstack

Open Pi in the project directory. Give `/poteto-mode` a specific goal and an observable acceptance check.

```text
/poteto-mode Fix duplicate notifications after retry. Reproduce the bug, keep the API unchanged, and verify that the focused tests pass.
```

1. Pi reads pstack's Poteto Mode and opens the playbook for the task. For a bug, it reproduces the failure and traces the cause before editing. For a feature or refactor, it identifies the affected interfaces and the checks that will show the change works.
2. The parent session owns the change. It can delegate local investigation or routine work to Luna, scoped implementation to Sol, and design or review to Astra. The parent reviews the diff and runs the acceptance check against the changed artifact.
3. Read the result and the verification evidence. Send a follow-up in the same session to refine the change or check another case.

`/poteto-mode` connects the upstream playbooks to `pi-subagents` and the bundled OpenAI model settings. When several designs are viable, the Arena playbook compares Sol and Astra candidates in separate worktrees against the same checks. The parent selects the result. [Poteto Mode playbooks](https://github.com/backnotprop/pstack/tree/16c0dd4f8ba0b3a56e73216298948df6950f2d55/skills/poteto-mode/playbooks)

Use individual skills for narrower tasks.

| Task | Pi command |
| --- | --- |
| Trace behavior or find the reason for a past change | `/skill:how`, `/skill:why` |
| Reproduce a bug with a test or plan a benchmark | `/skill:tdd`, `/skill:benchmark-checklist` |
| Model a state machine or set up project-specific verification | `/skill:statechart`, `/skill:create-formal-verification-skill` |
| Resolve unclear requirements or domain terms | `/skill:grill-with-docs`, `/skill:grilling`, `/skill:domain-modeling` |
| Turn a session lesson into reusable documentation | `/skill:retro`, `/skill:writing-for-agents` |
| Define a repeatable workflow or run a bounded review and fix cycle | `/skill:loop-me`, `/review-loop` |

`/skill:statechart` can run TLA+ checks with the bundled TLC 1.7.4. For Lean proofs, provide the corresponding Lean toolchain. To load a repository-local skill you have reviewed, start Pi with `--approve` for that project.

For recurring checks, add `-e npm:@getpie/pi-loop@0.0.7` to the same Pi launch command. The first load downloads the extension. In that session, give `/loop` an interval, a check, and a stop condition.

```text
/loop 5m Run the focused tests and report the result. Delete this loop when the tests pass.
```

Use `/loops` to pause or remove a check. Resume with the same `-e` option to restore its schedule. Checks run while the Pi session is open. [pi-loop documentation](https://pi.dev/packages/@getpie/pi-loop)

## Configuration

| Component | Default behavior |
| --- | --- |
| Pi 1.8.0 | GPT-6.2 Sol at `xhigh`. Project package trust and idle cache warming are disabled. |
| pi-accounts | Saves both OpenAI OAuth profiles and exposes account status in the footer. |
| SoL-Pi v2 | Active in the parent session. Sol writes compaction summaries. The upstream policy can hand work off to Luna and return it to Sol. |
| pi-subagents | Scout, worker, and researcher use Luna. Oracle, reviewer, and evidence auditor use Astra. Oracle uses the parent conversation. Research and evidence-audit children have direct Web tools. Use `/parallel-research`, `/parallel-review`, or `/review-loop` to start a workflow. |
| pi-web-access | Exposes Web tools on demand through Code Mode. Search uses Luna, URL fetch uses direct HTTP, and optional summaries use Sol. |
| Ponytail | Applies the upstream `full` policy in the main session and worker sessions by default. Use `/ponytail` to change the main session mode and `/skill:ponytail-review` or `/skill:ponytail-audit` for a focused review. |
| pi-fff | Provides indexed `fffind`, `ffgrep`, and `@` completion. FFF skips indexing at the home-directory root and skips symlink targets. Use Pi's `find` and `grep` for exact scoped searches. |
| pi-context-view | `/context usage` shows the breakdown. After the first request, `/context injections` shows the effective prompt and tool definitions. |
| pi-btw | `/btw` opens a side conversation with Luna at `medium`. The side pane keeps the main session in view on wide terminals. |
| pi-powerline-footer | Shows account status, branch, context, and cache-hit rates for the session and last request. Git polling checks the branch only. |
| pstack | Poteto Mode, its playbooks, and task-specific skills load on demand. The image supplies its OpenAI model settings. |

The image uses the Docker-enabled `sbx/shell-docker-image` base and Node.js 26.14.0. The Dockerfile pins both image digests, SoL-Pi, and the TLC checksum. `settings.json` pins the npm packages and the Git revisions for pstack and Matt Pocock's skills.
