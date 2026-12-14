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

These are routing choices for Pi. There are no per-role Pi scores in the source. The [OpenAI selection guide](https://developers.openai.com/api/docs/guides/model-selection) recommends Sol medium for routine changes and Astra for demanding investigations. Pi calls the middle level `medium`.

| Decision | Evidence and trade-off |
| --- | --- |
| Keep Astra high for the lead | It has the highest Terminal score. Its index matches xhigh at USD 1.20 less and 3.9 fewer minutes per task. |
| Reserve Astra xhigh for the oracle | Use it when evidence conflicts. Max gains one index point and takes 8.3 more minutes per task. |
| Use Astra low for a scoped search or comment check | Both have a narrow brief and can hold up the next step. Astra low took 6.1 minutes per coding task against 7.2 for Sol low. The extra USD 0.19 buys no general accuracy advantage. Check the result before acting. |
| Replace Sol high with Astra medium for bug fixes | Terminal rises from 54 to 63. Mean time falls from 10.6 to 8.1 minutes. Cost rises from USD 0.76 to 1.05. Use the same level for performance issues, design and review. |
| Keep Sol medium for features, refactoring and Hillclimb | Astra medium saves only 0.3 minutes on average and costs USD 0.48 more. Repeated trials multiply that cost. |
| Keep Sol low for checks, mechanical edits and Swarm | Sol low costs the least of these ten settings. The lead supplies the check and diagnoses failures. |
| Use two models for Arena and Interrogate | For Arena, Astra medium and Sol xhigh both score 50. The former scores higher on Terminal and the latter on Q&A. For Interrogate, the two high settings take about the same time. Require a reproduction for each finding. |

## Independent settings

For `/btw`, the first answer token matters more than the duration of a coding task. Artificial Analysis reports 1.90 seconds for [Sol low](https://artificialanalysis.ai/models/gpt-6-2-sol) and 2.33 for [Astra low](https://artificialanalysis.ai/models/gpt-6-3-astra) on the API. Keep Sol low.

[pi-web-access 0.48.0](https://www.npmjs.com/package/pi-web-access/v/0.48.0) sends a bare model ID for hosted search. Keep Sol for search, Sol low for query rewriting and optional summaries, Sol medium for synthesis and Sol high for checking decisive claims. The [effort guide](https://developers.openai.com/api/docs/guides/deployment-checklist) supports lower effort for routine transformations. Coding benchmarks give no direct evidence of citation accuracy.

## Verify the decisions locally

Compare one change at a time. Use the same project revision, inputs and checks. Run each case several times in a clean checkout. Include a lookup with a known location, a comment with a required notice, a reproducible defect, a passing control and a feature. For Web research, include a claim with conflicting sources.

Count correct results, missed defects and false alarms. Include retries in the cost. Measure time from the lead's first request to the final check. For parallel tasks, measure the time until all required results arrive. Retain a faster setting only if it meets the acceptance criteria.
