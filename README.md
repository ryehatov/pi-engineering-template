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

Run `/login openai` and select **Sign in with ChatGPT**. If the browser cannot reach the sandbox callback, paste the full redirect URL into the Pi login prompt. Keep API-key bindings and other provider credentials out of this sandbox. [Pi subscription authentication](https://docs.pi.dev/latest/subscriptions).

After login, check that the credential type is `oauth` and the three configured models are available.

```sh
pi auth check --provider openai --json
pi --list-models 'openai/gpt-6'
pi list
```

For live qualification, send a short prompt to each configured model. Each request uses plan quota.

```sh
for model in gpt-6.2-sol gpt-6.2-astra gpt-6-luna; do
  env -u OPENAI_API_KEY pi --print --no-session --no-tools \
    --model "openai/$model" 'Reply with OK.'
done
```

## Configuration

| Component | Default behavior |
| --- | --- |
| Pi 1.8.0 | GPT-6.2 Sol at `xhigh`. Project package trust and idle cache warming are disabled. |
| SoL-Pi v2 | Uses GPT-6 Luna for hand-off, judgment, and summarization via the same OpenAI login. Starts checking for a hand-off after ten model calls. |
| pi-subagents 0.90.0 | Scout and worker use GPT-6 Luna for routine tasks. Oracle and reviewer use GPT-6.2 Astra for independent assessment. The child model scope is OpenAI GPT. |
| pi-web-access 0.48.0 | Exposes web tools on demand through native Code Mode. Search uses GPT-6 Luna and URL fetch uses direct HTTP. |
| pstack | Explicit skills for code investigation, test-driven development, benchmark design, and creating or maintaining a project formal-verification skill. |

The image uses the Docker-enabled `sbx/shell-docker-image` base and Node.js 26.14.0. The Dockerfile pins both image digests and both Git dependencies. `settings.json` pins the Pi packages. SoL-Pi is installed from the `v2/pi` directory of the pinned `sol-pi-v2-exp` revision.

Sol owns the design, integration, and acceptance checks. [The workflow](AGENTS.md) applies Lauren Tan's pstack principles on delegation, subtraction, and verification through Pi's built-in session context and `pi-subagents`. [Poteto mode](https://github.com/backnotprop/pstack/blob/16c0dd4f8ba0b3a56e73216298948df6950f2d55/skills/poteto-mode/SKILL.md).

Use `/skill:how`, `/skill:why`, `/skill:tdd`, or `/skill:benchmark-checklist` to run a pstack workflow. Use `/skill:create-formal-verification-skill` when a project needs a reusable verification workflow.

Pi's model scope controls startup and model cycling. Keep the sandbox's credential store limited to the OpenAI OAuth login. SoL-Pi's dollar estimates use API list prices. Pro measures usage against the account's plan quota.
