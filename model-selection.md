# Model selection

Use [pstack-models.md](pstack-models.md) to tune the delegated tasks. Use [settings.json](settings.json) for the lead and specialist defaults. The [role table](README.md#models-and-delegation) shows which setting applies.

## Evidence

The table uses the Codex rows in the [Artificial Analysis comparison](https://artificialanalysis.ai/agents/coding-agents/comparisons/codex-vs-deepseek-harness#models), read on 2026-12-14. The [Coding Agent Index v2.1](https://artificialanalysis.ai/methodology/coding-agents-benchmarking) gives equal weight to FrontierCode-AA 2.0, Terminal-Bench 4.1 and SWE-Atlas-QnA-AA. Higher scores are better. Cost and elapsed time are averages per task.

| Model | Thinking | Index | FrontierCode | Terminal | Q&A | API USD | Minutes |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| GPT-6.3 Astra | low | 34 | 26 | 44 | 33 | 0.52 | 6.1 |
| GPT-6.3 Astra | medium | 50 | 40 | 63 | 47 | 1.05 | 8.1 |
| GPT-6.3 Astra | high | 54 | 44 | 67 | 50 | 2.15 | 10.5 |
| GPT-6.3 Astra | xhigh | 54 | 43 | 66 | 52 | 3.35 | 14.4 |
| GPT-6.3 Astra | max | 55 | 45 | 66 | 55 | 6.20 | 22.7 |
| GPT-6.2 Sol | low | 37 | 28 | 41 | 42 | 0.33 | 7.2 |
| GPT-6.2 Sol | medium | 45 | 36 | 49 | 50 | 0.57 | 8.4 |
| GPT-6.2 Sol | high | 47 | 38 | 54 | 51 | 0.76 | 10.6 |
| GPT-6.2 Sol | xhigh | 50 | 40 | 58 | 51 | 0.90 | 12.6 |
| GPT-6.2 Sol | max | 49 | 42 | 58 | 46 | 1.22 | 17.5 |

These figures describe Codex runs. Pi uses different prompts and tools. The scores are rounded. Small differences can arise from run variation. The API estimates do not predict [ChatGPT plan usage](https://help.openai.com/en/articles/20001275-chatgpt-work-and-codex).

## Decisions for pstack

- **Lead and oracle.** The lead integrates work and checks the product. Astra high has the highest Terminal score in the table. It matches the index of xhigh and takes 3.9 fewer minutes per task. Use xhigh for a separate diagnosis when evidence conflicts. [OpenAI's guidance](https://developers.openai.com/api/docs/guides/model-selection) recommends that level for conflicting studies. Max adds one index point over xhigh and takes 8.3 more minutes.
- **Implementation and checks.** Sol medium gains eight index points over low for an extra USD 0.24 per task. Use medium for implementation and repeated benchmark trials. Keep low for prescribed checks and small edits. Use high for bug fixes that require investigation and a reproduction.
- **Review and experiments.** Astra medium and Sol xhigh both score 50. Astra finishes sooner and scores higher on Terminal. Sol costs less and scores higher on Q&A. Use Astra for review and performance work. Run both for Arena. For Interrogate, both high settings have similar average task times. Each reviewer must reproduce the defect.
- **Limits.** The data do not establish the best model for each Pi role. The panel uses two models from one vendor. Neither panel provides a cross-vendor review.

## Independent settings

For side conversations, time to the first answer token matters. Artificial Analysis reports 1.87 seconds for [Sol low](https://artificialanalysis.ai/models/gpt-6-2-sol), 3.57 for Sol medium and 4.19 for [Luna medium](https://artificialanalysis.ai/models/gpt-6-luna). These are API measurements. The old side conversation used Luna medium. The default now uses Sol low.

Hosted search accepts a bare model ID in [pi-web-access 0.48.0](https://www.npmjs.com/package/pi-web-access/v/0.48.0). Sol handles retrieval. Use low for a query rewrite or a short summary. Keep source synthesis at medium. Use high to check a claim against the original source. These choices follow [OpenAI's effort guidance](https://developers.openai.com/api/docs/guides/deployment-checklist). The coding scores do not measure citation accuracy.

## Check a change

Compare one setting at a time on the same revision with the same inputs and acceptance checks. Repeat each task from a clean state. Include a known defect, a passing control, a feature, a performance regression and a claim with conflicting sources. Count accepted results, missed defects and false alarms. Include retries in cost and measure elapsed time from the lead's first request to the final check. Keep a faster setting only if the required checks still pass.
