import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

const defaultObjective =
  "Inspect the current project against its specification. Implement missing behavior, repair failures " +
  "and explore a 100x speedup and a 50% reduction in production code where meaningful. " +
  "Preserve existing behavior outside intended changes. Report measured results.";

export default function (pi: ExtensionAPI) {
  pi.registerCommand("develop", {
    description: "Develop the current project with pstack and verify the result",
    async handler(args, ctx) {
      const goal = pi.getCommands().find(command => command.name === "goal" && command.source === "extension");
      if (!goal || !goal.sourceInfo.source.startsWith("npm:pi-verified-goal@")) {
        ctx.ui.notify("The pi-verified-goal extension must provide /goal to start development.", "error");
        return;
      }
      const objective = args.trim() || defaultObjective;
      // The upstream option parser also scans quotes in the objective. A JSON string preserves literal input.
      let request = objective;
      if (/['"]/.test(objective)) {
        const content = JSON.stringify(objective).slice(1, -1).replaceAll('\\"', '\\u0022');
        request = `Use the exact objective in this JSON string: "${content}"`;
      }
      pi.sendUserMessage(`/goal --no-audit --verify ./scripts/verify -- ${request}`, { expandPromptTemplates: true });
    },
  });
}
