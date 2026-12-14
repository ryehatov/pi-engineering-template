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

The lead runs GPT-6.3 Astra at `high`. It chooses a pstack playbook, sets the acceptance check and integrates the result. [pi-subagents](https://github.com/nicobailon/pi-subagents/blob/v0.90.0/docs/configuration.md) runs the delegated work. The [Pi guide](agent/skills/pi-engineering/SKILL.md) defines the handoff. See the [benchmark results and trade-offs](model-selection.md).

[pstack-models.md](pstack-models.md) sets the model and thinking level for each playbook task. The [subagent tool description](agent/subagent-tool-description.md) tells the lead where to pass the complete `provider/model:level` in each call. This selection applies to one task.

| Assignment | Pi agent | Model and thinking |
| --- | --- | --- |
| Feature, refactoring or one Hillclimb trial | `poteto-agent` | GPT-6.2 Sol `medium` |
| Bug fix, performance issue, design or prose | `poteto-agent` | GPT-6.3 Astra `medium` |
| Mechanical edit | `worker` | Sol `low` |
| Verification or Swarm slice | `delegate` | Sol `low` |
| Arena or Eval | One `delegate` per model | Astra `medium` and Sol `xhigh` |
| Interrogate | One `delegate` per model | Astra `high` and Sol `high` |

For a bug, the lead reproduces the failure. It assigns the investigation and fix to `poteto-agent` on Astra `medium`. A separate `delegate` runs the specified check on Sol `low` without changing the source. The lead examines the evidence and retests the integrated change.

[settings.json](settings.json) supplies the specialist defaults. Both `scout` and `comment-sicko` use Astra `low`. They can inspect files without shell or edit access. Give the comment checker and the Astra `medium` reviewer a patch that includes committed changes. Reserve `oracle` on Astra `xhigh` for unresolved diagnoses or conflicting evidence. Use `options.context: "fresh"` for an independent diagnosis. The two models share a vendor, so cross-vendor review remains unavailable.

### Migration from scripted workflows

This version uses the [structured inputs](subagent-config.json) of pi-subagents 0.90.0. For a single assignment, pass `agent`, `task` and `model`. For parallel work, put those fields in each element of `tasks`. Use `chain` for a fixed sequence. Put `async: false` on the outer call when the lead needs the result before it can proceed. For parallel edits, start from a clean checkout and set `worktree: true` on the outer call.

The template disables `workflow` scripts, named workflows and the standalone shortcuts `/gather-context-and-clarify`, `/parallel-research`, `/parallel-review` and `/review-loop`. Replace `workflow: "parallel", args: { tasks: [...] }` with `tasks: [...]`. Use pstack for workflow decisions. Rebuild the image and start a new sandbox. Existing sandboxes retain their previous setup.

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
| Compare solutions or challenge a change | `/skill:arena`, `/skill:interrogate` |
| Inspect prompt usage | `/context usage`, `/context injections` after the first request |
| Open a side conversation | `/btw` with Sol at `low` |

Project packages and project skills require trust. Use `--approve` only after reviewing the project. Pi still reads project context files. The image includes TLC 1.7.4 for statecharts. For Lean proofs, use Lean v4.34.1. The pstack PR watcher needs Bun. Use `gh pr checks` for a status check.

For a separate recurring check, add `-e npm:@getpie/pi-loop@0.0.7` to the launch command. The first load downloads the extension. Run the check once, then give `/loop` an interval and a stop condition. Use `/loops` to manage it. Resume with the same option. Keep a single continuation mechanism for each goal.

## Verify the template

Run the following command in the checkout after building the image. The [offline test](tests/verify.mjs) starts Pi with a scripted model in a temporary project. It reads the model catalog, lists the effective agents and checks parallel assignments, Web settings, skill discovery and Ponytail. It also checks that the objective reaches the model intact and that a failed verification requires a retry. No login is required.

```sh
docker run --rm --network none --entrypoint node \
  -v "$PWD/tests:/checks:ro" "$image" /checks/verify.mjs
```

The [Dockerfile](Dockerfile) pins the sandbox base, Node.js 26.14.0, Pi 1.10.0 and the TLC checksum. The package list pins npm versions and Git revisions. The build checks the source hash of pi-verified-goal 0.2.0 before it fixes an empty stdin write that can cause `EPIPE` on short Git commands. Recheck this fix when updating that package. Pi uses built-in compaction. Code Mode exposes Web tools on demand. The researcher and evidence auditor have direct Web tools. FFF provides indexed search. Use Pi's `find` and `grep` for exact scoped searches.
