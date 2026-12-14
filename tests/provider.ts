import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { fauxAssistantMessage, fauxProvider, fauxToolCall } from "@earendil-works/pi-ai";

export default function (pi: ExtensionAPI) {
  const test = fauxProvider({ provider: "fixture", models: [{ id: "offline" }] });
  pi.registerProvider(test.provider);
  pi.on("before_agent_start", (event, ctx) => {
    if (event.messageType !== "custom") return;
    const goal_id = String(event.message.content).match(/goal_id="([^"]+)"/)?.[1];
    if (!goal_id) throw new Error("Missing goal ID");
    const models = ctx.modelRegistry.getAll()
      .filter(model => model.provider === "openai-codex")
      .map(({ provider, id, reasoning, thinkingLevelMap }) =>
        ({ provider, id, fullId: `${provider}/${id}`, reasoning, thinkingLevelMap }));
    pi.appendEntry("template-catalog", models);
    const claim = () => fauxAssistantMessage(
      fauxToolCall("goal_complete", { goal_id, summary: "Check the fixture" }),
      { stopReason: "toolUse" },
    );
    test.setResponses([
      ...(pi.getActiveTools().includes("subagents_enable")
        ? [fauxAssistantMessage(fauxToolCall("subagents_enable", {}), { stopReason: "toolUse" })]
        : []),
      fauxAssistantMessage(fauxToolCall("subagent", {
        action: "list", options: { agentScope: "user", capabilities: true },
      }), { stopReason: "toolUse" }),
      claim(),
      claim(),
    ]);
  });
}
