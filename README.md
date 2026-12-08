# Pi engineering template

A Docker Sandbox image for [Pi](https://pi.dev/) with ChatGPT Pro, selected [pstack](https://github.com/backnotprop/pstack) skills, and [SoL-Pi v2](https://github.com/NVlabs/SoL-Pi/tree/sol-pi-v2-exp/v2/pi).

## Build and start

Install [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/install/) and a Docker engine that can build and save images. Run these commands from the template checkout.

```sh
image="local/pi-engineering:$(git rev-parse --short HEAD)"
docker build -t "$image" .
docker image save -o pi-engineering.tar "$image"
sbx template load pi-engineering.tar
sbx run --pull never --template "$image" shell /path/to/project
```

Start Pi in a fresh sandbox with the OpenAI model selected explicitly.

```sh
env -u OPENAI_API_KEY pi --provider openai --model gpt-6.2-sol
```

## Use two ChatGPT accounts

In Pi, run `/accounts`, choose **OAuth login → OpenAI**, and save each ChatGPT account with a distinct name. If the browser cannot reach the sandbox callback, paste the full redirect URL into the login prompt. Store the two OAuth profiles in the sandbox's Pi home. [pi-accounts documentation](https://pi.dev/packages/@narumitw/pi-accounts).

```sh
env -u OPENAI_API_KEY PI_ACCOUNT=work pi --provider openai --model gpt-6.2-sol
env -u OPENAI_API_KEY PI_ACCOUNT=personal pi --provider openai --model gpt-6.2-sol
```

Replace `work` and `personal` with the saved names. The footer shows the active account. `PI_ACCOUNT` pins the account for the process, including child sessions, and takes precedence when resuming an existing session. Resume a session under its original account. Use `/accounts` without `PI_ACCOUNT` to manage saved accounts and switch an individual session. For work that you intend to delegate, start Pi with the account pinned.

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
| pi-accounts | Saves both OpenAI OAuth profiles and exposes the active account in the footer. |
| SoL-Pi v2 | Uses GPT-6 Luna for hand-off, judgment, and summarization via the same OpenAI login. Starts checking for a hand-off after ten model calls. |
| pi-subagents | Scout and worker use Luna. Oracle and reviewer use Astra. Ask for a specific role or run `/gather-context-and-clarify`, `/parallel-review`, or `/review-loop`. |
| pi-web-access | Exposes web tools on demand through Code Mode. Search uses Luna and URL fetch uses direct HTTP. |
| Ponytail | Applies the upstream `full` policy by default. Use `/ponytail` to change modes and `/skill:ponytail-review` or `/skill:ponytail-audit` for a focused review. |
| pi-fff | Provides indexed `find`, `grep`, and `@` completion in the main Pi session. It skips indexing when launched from the home directory. Use `rg -F` for exact literal matching. |
| pi-context-view | `/context usage` shows the breakdown. After the first request, `/context injections` shows the effective prompt and tool definitions. |
| pi-btw | `/btw` opens a side conversation with Luna at `medium`. The side pane keeps the main session in view on wide terminals. |
| pi-powerline-footer | Shows the active account, branch, context, and cache reads for the session and last request. Git polling checks the branch only. |
| pstack | Explicit skills for code investigation, test-driven development, benchmark design, and creating or maintaining a project formal-verification skill. |

The image uses the Docker-enabled `sbx/shell-docker-image` base and Node.js 26.14.0. The Dockerfile pins both image digests and both Git dependencies. `settings.json` pins the Pi packages. SoL-Pi is installed from the `v2/pi` directory of the pinned `sol-pi-v2-exp` revision.

Sol remains the primary model for integrating work and checking results. The shipped pstack and Ponytail skills supply task-specific guidance, and the `pi-subagents` profiles set the role models.

Use `/skill:how`, `/skill:why`, `/skill:tdd`, or `/skill:benchmark-checklist` to run a pstack workflow. Use `/skill:create-formal-verification-skill` when a project needs a reusable verification workflow.

SoL-Pi's dollar estimates use API list prices. Pro usage counts against the selected account's plan quota.
