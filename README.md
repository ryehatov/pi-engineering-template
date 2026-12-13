# Pi engineering template

Run [Pi](https://pi.dev/) in a Docker Sandbox with a ChatGPT Pro or Business account. [pstack](https://github.com/backnotprop/pstack/tree/16c0dd4f8ba0b3a56e73216298948df6950f2d55) selects the engineering workflow. [Ponytail](https://github.com/DietrichGebert/ponytail/tree/v5.4.0) guides implementation and review. For autonomous work, `/develop` starts a goal with an executable acceptance check.

## Build and start

Install [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/install/) and a Docker engine with BuildKit. Run these commands in the template checkout. Replace `/path/to/project` with the project you want to change.

```sh
image="local/pi-engineering:$(git rev-parse --short HEAD)"
docker build -t "$image" .
docker image save -o pi-engineering.tar "$image"
sbx template load pi-engineering.tar
sbx run --name pi-my-project --pull never --template "$image" shell /path/to/project
```

After an update, rebuild and load the image. Choose a new sandbox name. Run `sbx ls` to see existing sandboxes. Reusing a name reattaches to the original environment with its saved accounts.

Start Pi in the target project root.

```sh
env -u OPENAI_API_KEY pi --provider openai-codex --model gpt-6.3-astra --thinking high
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

## Choose an account

Run `/accounts` in Pi. Select **OAuth login → OpenAI Codex (legacy)**. Save your ChatGPT Pro profile as `pro` and your Business profile as `business`. If the browser cannot reach the callback, paste the full redirect URL into the login prompt.

For delegated work, start Pi with a pinned profile. Set `profile` to `pro` or `business`.

```sh
profile=pro
env -u OPENAI_API_KEY PI_ACCOUNT="$profile" pi --provider openai-codex --model gpt-6.3-astra --thinking high \
  --session-dir "$HOME/.pi/agent/sessions-by-account/$profile$(pwd -P)"
```

`PI_ACCOUNT` takes precedence over saved selections in the session and its children. For a pinned profile, the footer shows the literal `PI_ACCOUNT`. Without a pin, it shows the name selected through `/accounts`. Keep sessions separate by profile and project. To reopen a session from an older location, use `--session FILE` with its original profile. Give `/skill:recall` the current session directory. The agent checks the current transcript via `PI_SESSION_FILE`. Its local decision log stays outside the checkout under `~/.local/state/pi/$PI_SESSION_ID/`. [Account selection](https://pi.dev/packages/@narumitw/pi-accounts)

## Choose a workflow

| Request in Pi | Result |
| --- | --- |
| `Fix duplicate notifications after a retry.` | The lead selects a pstack playbook, reproduces the failure and checks the fix. |
| `/develop Add resumable imports. After a restart each record must appear exactly once.` | Pi continues the goal across turns and checks the result with `./scripts/verify`. |
| `/develop` | Compare the product with its specification, fix confirmed gaps and measure useful optimizations. |
| `/ponytail-review` | Review a diff and report concrete findings without edits. |
| `/ponytail-audit` | Inspect the codebase and rank risks without edits. |
| `/ponytail-debt` | List documented shortcuts and their limits. |

The global [AGENTS.md](agent/AGENTS.md) routes engineering requests to the [pi-engineering skill](agent/skills/pi-engineering/SKILL.md). The lead reads Poteto Mode, the relevant playbook and the skills for that phase. Most pstack skills are hidden from automatic discovery. They remain available by path and by `/skill:<name>`. Use `/skill:pi-engineering` to load the workflow manually. Only `/develop` and `/goal` start a goal.

Ponytail injects its active mode into the lead and each implementation session. Use `/ponytail status` and `/ponytail lite|full|ultra|off`. New sessions start in `full` unless you change the default with `/ponytail default <mode>` or set `PONYTAIL_DEFAULT_MODE`. A fresh worker uses its own default. The package filter omits the duplicate `/skill:ponytail` entry and keeps all six helper commands. `/ponytail-gain` shows upstream measurements. Use the project benchmark for local results. Invoke `/ponytail-task-to-pr` only when you intend to publish a PR and post reviews.

### Autonomous development

Use [`/develop`](agent/extensions/develop.ts) in the Pi terminal or a running RPC session. Keep the session open. One-shot `pi --print` can exit before the goal starts. The preset uses [pi-verified-goal](https://www.npmjs.com/package/pi-verified-goal/v/0.2.0) with `--no-audit --verify ./scripts/verify`. The command runs in the target project. A nonzero exit returns the output to the agent and keeps the goal active. Exit zero accepts the completion claim. The preset does not start a separate model auditor.

Reuse the project's verifier when available. Otherwise the workflow directs the agent to create an executable script that runs the required native checks and tests the requested behavior. For resumable imports, interrupt an import after a write, restart it and compare the resulting records with the input. A check that only builds the CLI cannot establish this property.

With no objective, the preset explores a 100× speedup and 50% less production code where measurable. These are stretch targets. Give an explicit threshold to make it a requirement. A specific objective replaces the entire default.

Use `/goal status`, `/goal pause` and `/goal resume`. Reopening a session pauses an active goal. The defaults allow 30 automatic continuations and pause after five consecutive unchanged Git snapshots. The verifier receives a termination signal after 30 minutes. For a longer job, validate the completed result against the current revision, working tree and inputs. Reject stale, interrupted or incomplete runs.

To choose another verifier or set a budget, use the native command. Keep `--no-audit` when relying on `PI_ACCOUNT`. The separate auditor initially disables extensions, so it can miss the pinned account.

```text
/goal --no-audit --verify "npm test" --time 2h --tokens 500k Add resumable imports
```

### Models and delegation

The lead runs pstack on `openai-codex/gpt-6.3-astra:high`. It chooses the playbook, reviews the changes and checks the result. [pi-subagents](https://github.com/nicobailon/pi-subagents/blob/v0.90.0/docs/tool-reference.md) runs the delegated steps. See the [measurements and selection criteria](model-selection.md).

The [Pi workflow](agent/skills/pi-engineering/SKILL.md) maps each pstack Task to an agent. The lead reads [pstack-models.md](pstack-models.md) and passes the full `provider/model:level` as `model`. That value overrides the agent default for one call. If omitted, `poteto-agent` and `delegate` default to Sol `medium`. The table shows the assignments for GPT-6.3 Astra and GPT-6.2 Sol.

| pstack task | Pi agent | Model and thinking |
| --- | --- | --- |
| Feature, refactoring, one Hillclimb trial | `poteto-agent` | Sol `medium` |
| Bug investigation and fix | `poteto-agent` | Sol `high` |
| Performance issue, design decision or prose | `poteto-agent` | Astra `medium` |
| Mechanical edit or verification | `worker` | Sol `low` |
| Swarm slices | `delegate` | Sol `low` |
| Arena candidates | One `delegate` per model | Astra `medium` and Sol `xhigh` |
| Interrogate reviewers | One `delegate` per model | Astra `high` and Sol `high` |

For example, a bug fix uses `poteto-agent` with `openai-codex/gpt-6.2-sol:high`. A separate worker runs the specified regression check with `openai-codex/gpt-6.2-sol:low`. The lead decides what to do with a failure. Both panel models use OpenAI, so Arena skips the cross-vendor judge.

[settings.json](settings.json) sets the defaults for specialist calls. The lead uses `scout` and `comment-sicko` on Sol `low` for local searches and comment checks. A separate `reviewer` uses Astra `medium`. Give it the diff. The reviewer and comment reviewer have no shell or edit tools. Reserve `oracle` (Astra `xhigh`) for unresolved diagnoses or conflicting evidence. It normally shares the lead's conversation. Request `options.context: "fresh"` for an independent check.

### Side conversations and Web search

These settings are independent of pstack. [pi-btw.json](pi-btw.json) starts `/btw` on Sol `low`. A change to the thinking level applies to that thread.

[web-search.json](web-search.json) selects `gpt-6.2-sol` for hosted search. This field takes a model ID only. Query rewriting and optional summaries each use Sol `low`. For research, `researcher` uses Sol `medium` to synthesize sources. The `evidence-auditor` uses Sol `high` to check decisive claims.

### Check model access

To check each model under the selected profile, run two short requests. Each consumes plan quota. This checks access to the models at the specified levels. It does not test hosted search.

```sh
for model in gpt-6.3-astra:high gpt-6.2-sol:medium; do
  env -u OPENAI_API_KEY PI_ACCOUNT="$profile" pi --print --no-session --no-tools \
    --model "openai-codex/$model" 'Reply with OK.'
done
```

## Other commands

| Task | Commands |
| --- | --- |
| Trace behavior or a past change | `/skill:how`, `/skill:why` |
| Check a regression or a benchmark | `/skill:tdd`, `/skill:benchmark-checklist` |
| Exercise the running product | `/skill:create-verification-skill`, `/skill:maintain-verification-skill` |
| Verify a property | `/skill:statechart`, `/skill:create-formal-verification-skill`, `/skill:maintain-formal-verification-skill` |
| Review instructions and prose | `/skill:no-prose`, `/skill:technical-writing`, `/skill:unslop` |
| Run a standalone pi-subagents prompt | `/parallel-research`, `/parallel-review`, `/review-loop` |
| Inspect prompt usage | `/context usage`, `/context injections` after the first request |
| Open a side conversation | `/btw` with Sol at `low` |

Project packages and project skills require trust. Use `--approve` only after reviewing the project. Pi still reads project context files. The image includes TLC 1.7.4 for statecharts. For Lean proofs, use Lean v4.34.1. The pstack PR watcher needs Bun. Use `gh pr checks` for a status check.

For a separate recurring check, add `-e npm:@getpie/pi-loop@0.0.7` to the launch command. The first load downloads the extension. Run the check once, then give `/loop` an interval and a stop condition. Use `/loops` to manage it. Resume with the same option. Keep a single continuation mechanism for each goal.

## Verify the template

Run the following command in the checkout after building the image. The [offline test](tests/verify.mjs) checks pstack model selection, role defaults, Web and side conversation settings, skill discovery, Ponytail injection and a failed verification followed by a successful retry. It uses a scripted model and a temporary project. It needs no login.

```sh
docker run --rm --network none --entrypoint node \
  -v "$PWD/tests:/checks:ro" "$image" /checks/verify.mjs
```

The [Dockerfile](Dockerfile) pins the sandbox base, Node.js 26.14.0, Pi 1.10.0 and the TLC checksum. The package list pins npm versions and Git revisions. Pi uses built-in compaction. Code Mode exposes Web tools on demand. The researcher and evidence auditor have direct Web tools. FFF provides indexed search. Use Pi's `find` and `grep` for exact scoped searches.
