import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const defaultObjective =
  "Check the current project against its specification. Implement missing behavior and fix failures. " +
  "Where measurable, explore a 100x speedup and a 50% reduction in production code as stretch targets. " +
  "Preserve behavior outside the intended changes. Report the measurements.";

export default function (pi: ExtensionAPI) {
  pi.registerCommand("develop", {
    description: "Run a pstack development goal with ./scripts/verify",
    async handler(args, ctx) {
      const commands = pi.getCommands();
      const goal = commands.find(c => c.source === "extension" && c.name === "goal");
      const workflow = commands.find(c => c.source === "skill" && c.name === "skill:pi-engineering");
      if (goal?.sourceInfo.scope !== "user" || !goal.sourceInfo.source.startsWith("npm:pi-verified-goal@") ||
          !pi.getActiveTools().includes("goal_complete")) {
        return ctx.ui.notify("Enable pi-verified-goal and its goal_complete tool to use /develop.", "error");
      }
      if (workflow?.sourceInfo.scope !== "user") {
        return ctx.ui.notify("Restore the global pi-engineering skill before using /develop.", "error");
      }
      // /goal scans quotes after -- and XML-escapes the objective in each prompt.
      const objective = JSON.stringify(args.trim() || defaultObjective).slice(1, -1)
        .replaceAll('\\"', '\\u0022')
        .replaceAll("&", "\\u0026")
        .replaceAll("<", "\\u003c")
        .replaceAll(">", "\\u003e");
      pi.sendUserMessage(
        `/goal --no-audit --verify ./scripts/verify -- Follow ${workflow.sourceInfo.path}.\n` +
        `Decode this JSON string as the exact objective.\n"${objective}"`,
        { expandPromptTemplates: true },
      );
    },
  });
}
