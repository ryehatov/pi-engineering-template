import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { fauxAssistantMessage, fauxProvider, fauxToolCall } from "@earendil-works/pi-ai";

export default function (pi: ExtensionAPI) {
  const test = fauxProvider({ provider: "fixture", models: [{ id: "offline" }] });
  pi.registerProvider(test.provider);
  pi.on("before_agent_start", event => {
    if (event.messageType !== "custom") return;
    const goal_id = String(event.message.content).match(/goal_id="([^"]+)"/)?.[1];
    if (!goal_id) throw new Error("Missing goal ID");
    const claim = () => fauxAssistantMessage(
      fauxToolCall("goal_complete", { goal_id, summary: "Check the fixture" }),
      { stopReason: "toolUse" },
    );
    test.setResponses([claim(), claim()]);
  });
}
