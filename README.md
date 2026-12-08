# Pi engineering template

A Docker Sandbox image for [Pi](https://pi.dev/) with ChatGPT Pro, selected [pstack](https://github.com/backnotprop/pstack) skills, and [SoL-Pi v2](https://github.com/NVlabs/SoL-Pi/tree/sol-pi-v2-exp/v2/pi).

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

## Configuration

| Component | Default behavior |
| --- | --- |
| Pi 1.8.0 | GPT-6.2 Sol at `xhigh`. Project package trust and idle cache warming are disabled. |
| pi-accounts | Saves both OpenAI OAuth profiles and exposes account status in the footer. |
| SoL-Pi v2 | Available on demand. Normal sessions keep the selected model and use Pi's native context management. |
| pi-subagents | Scout, worker, and researcher use Luna. Oracle, reviewer, and evidence auditor use Astra. Oracle uses the parent conversation. Research and evidence-audit children have direct Web tools. Use `/parallel-research`, `/parallel-review`, or `/review-loop` to start a workflow. |
| pi-web-access | Exposes Web tools on demand through Code Mode. Search uses Luna, URL fetch uses direct HTTP, and optional summaries use Sol. |
| Ponytail | Applies the upstream `full` policy in the main session and worker sessions by default. Use `/ponytail` to change the main session mode and `/skill:ponytail-review` or `/skill:ponytail-audit` for a focused review. |
| pi-fff | Provides indexed `fffind`, `ffgrep`, and `@` completion. FFF skips indexing at the home-directory root and skips symlink targets. Use Pi's `find` and `grep` for exact scoped searches. |
| pi-context-view | `/context usage` shows the breakdown. After the first request, `/context injections` shows the effective prompt and tool definitions. |
| pi-btw | `/btw` opens a side conversation with Luna at `medium`. The side pane keeps the main session in view on wide terminals. |
| pi-powerline-footer | Shows account status, branch, context, and cache-hit rates for the session and last request. Git polling checks the branch only. |
| pstack | Explicit skills for code investigation, test-driven development, benchmark design, and creating or maintaining a project formal-verification skill. |

The image uses the Docker-enabled `sbx/shell-docker-image` base and Node.js 26.14.0. The Dockerfile pins both image digests, SoL-Pi, and the TLC checksum. `settings.json` pins the npm packages and the pstack Git revision.

Sol remains the primary model for integrating work and checking results. The shipped pstack and Ponytail skills supply task-specific guidance, and the `pi-subagents` profiles set the role models.

Use `/skill:how`, `/skill:why`, `/skill:tdd`, or `/skill:benchmark-checklist` to run a pstack workflow. Use `/skill:create-formal-verification-skill` when a project needs a reusable verification workflow.

`/skill:statechart` can run TLA+ checks with the bundled TLC 1.7.4. For Lean proofs, provide the corresponding Lean toolchain. To load a repository-local skill you have reviewed, start Pi with `--approve` for that project.

Add `-e /opt/sol-pi/v2/pi` to the Pi command for a separate opt-in session. With Sol, SoL-Pi can hand work to Luna and use summaries for earlier context.
