import assert from "node:assert/strict";
import { execFileSync, spawn } from "node:child_process";
import { once } from "node:events";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { homedir, tmpdir } from "node:os";
import { join } from "node:path";
import { createInterface } from "node:readline";
import { fileURLToPath } from "node:url";

process.env.PI_OFFLINE = "1";
const home = homedir();
const dir = join(home, ".pi/agent");
const settings = JSON.parse(readFileSync(join(dir, "settings.json")));
const subagents = join(dir, "npm/node_modules/pi-subagents/src");
const { discoverAgents, resolveAgentName } = await import(`${subagents}/agents/agents.js`);
const { resolveEffectiveSubagentModel } = await import(`${subagents}/runs/shared/model-resolution.js`);
const { resolveEffectiveThinking } = await import(`${subagents}/shared/model-info.js`);
const cwd = mkdtempSync(join(tmpdir(), "pi-template-"));
try {
  const { agents } = discoverAgents(cwd, "user", settings.defaultProvider, { projectTrusted: false });
  const role = name => resolveAgentName(name, agents).agent;
  const astra = "openai-codex/gpt-6.3-astra";
  const sol = "openai-codex/gpt-6.2-sol";
  assert.equal(`${settings.defaultProvider}/${settings.defaultModel}:${settings.defaultThinkingLevel}`, `${astra}:high`);
  const defaults = {
    oracle: `${astra}:xhigh`, reviewer: `${astra}:medium`,
    worker: `${sol}:low`, scout: `${sol}:low`, "comment-sicko": `${sol}:low`,
    delegate: `${sol}:medium`, "poteto-agent": `${sol}:medium`, researcher: `${sol}:medium`,
    "evidence-auditor": `${sol}:high`,
  };
  for (const [name, expected] of Object.entries(defaults)) {
    const agent = role(name);
    assert.ok(agent, name);
    assert.equal(`${agent.model}:${agent.thinking}`, expected, name);
  }
  assert.equal(role("advisor"), role("oracle"));
  for (const alias of ["developer", "coder", "implementer", "develop"]) {
    assert.equal(role(alias), role("worker"), alias);
  }
  for (const name of ["worker", "poteto-agent", "delegate"]) {
    assert.ok(role(name).subagentOnlyExtensions.some(path => path.endsWith("/@dietrichgebert/ponytail")), name);
  }
  assert.deepEqual(role("comment-sicko").tools, ["read", "grep", "find", "ls", "watchdog_diff"]);
  for (const name of ["researcher", "evidence-auditor"]) {
    assert.ok(role(name).subagentOnlyExtensions.some(path => path.endsWith("/pi-web-access")), name);
  }

  const lines = readFileSync(join(home, ".agents/pstack-models.md"), "utf8").split("\n");
  assert.ok(lines.includes("# defaults: 3"));
  const entries = lines.filter(line => line && !line.startsWith("#")).map(line => line.split(": "));
  const routes = Object.fromEntries(entries);
  assert.equal(entries.length, 9);
  assert.equal(routes["arena cross-judge pool"], "inherit-parent");
  const parent = { provider: settings.defaultProvider, id: settings.defaultModel };
  const available = [astra, sol].map(fullId => {
    const [provider, id] = fullId.split("/");
    return { provider, id, fullId, reasoning: true };
  });
  function checkRoute(key, name, ...expected) {
    const agent = role(name);
    const actual = routes[key].split(", ").map(model => {
      const selected = resolveEffectiveSubagentModel(model, agent.model, parent, available);
      assert.equal(resolveEffectiveThinking(selected, agent.thinking), model.split(":")[1], key);
      return selected;
    });
    assert.deepEqual(actual, expected, key);
  }
  checkRoute("feature, refactoring", "poteto-agent", `${sol}:medium`);
  checkRoute("bug-fix", "poteto-agent", `${sol}:high`);
  checkRoute("perf-issue", "poteto-agent", `${astra}:medium`);
  checkRoute("hillclimb", "poteto-agent", `${sol}:medium`);
  checkRoute("judgment and prose", "poteto-agent", `${astra}:medium`);
  checkRoute("swarm workers", "worker", `${sol}:low`);
  checkRoute("swarm workers", "delegate", `${sol}:low`);
  checkRoute("arena runners", "delegate", `${astra}:medium`, `${sol}:xhigh`);
  checkRoute("interrogate reviewers", "delegate", `${astra}:high`, `${sol}:high`);

  const btw = JSON.parse(readFileSync(join(dir, "pi-btw.json")));
  assert.equal(`${btw.model}:${btw.thinkingLevel}`, `${sol}:low`);
  assert.equal(btw.rememberThinkingLevelChanges, false);
  const search = JSON.parse(readFileSync(join(dir, "web-search.json")));
  assert.equal(search.openaiSearchModel, "gpt-6.2-sol");
  assert.equal(search.summaryModel, `${sol}:low`);
  assert.equal(search.queryRewriteModel, `${sol}:low`);

  execFileSync("git", ["init", "-q"], { cwd });
  mkdirSync(join(cwd, "scripts"));
  writeFileSync(join(cwd, "scripts/verify"), "#!/bin/sh\ncat >/dev/null\ntest -f retry && exit 0\ntouch retry\nexit 7\n", { mode: 0o755 });
  const fixture = fileURLToPath(new URL("./provider.ts", import.meta.url));
  const pi = spawn("pi", ["--offline", "--no-session", "--no-approve", "--mode", "rpc",
    "-e", fixture, "--model", "fixture/offline"], { cwd, stdio: ["pipe", "pipe", "inherit"], timeout: 60000 });
  const objective = `--verify false Don't drop "quotes"\n次の行\\`;
  const closed = once(pi, "close");
  const events = [];
  try {
    pi.stdin.write(JSON.stringify({ type: "get_commands" }) + "\n");
    pi.stdin.write(JSON.stringify({ type: "prompt", message: `/develop ${objective}` }) + "\n");
    for await (const line of createInterface({ input: pi.stdout })) {
      const event = JSON.parse(line);
      events.push(event);
      if (event.type === "agent_settled") break;
    }
  } finally {
    pi.stdin.end();
    assert.deepEqual(await closed, [0, null], "Pi did not exit cleanly");
  }
  assert.equal(events.at(-1)?.type, "agent_settled", "Pi exited before the goal settled");
  const commands = events.find(e => e.command === "get_commands").data.commands.map(c => c.name);
  for (const name of ["pi-engineering", "poteto-mode", "no-comments", "unslop", "create-formal-verification-skill"]) {
    assert.ok(commands.includes("skill:" + name), name);
  }
  for (const alias of ["review", "audit", "debt", "gain", "help", "task-to-pr"]) {
    assert.ok(commands.includes("ponytail-" + alias) && commands.includes("skill:ponytail-" + alias), alias);
  }
  assert.ok(!commands.includes("skill:ponytail"));
  const prompt = events.find(e => e.type === "message_end" && e.message.role === "system").message.sections;
  assert.match(prompt.project_context, /pi-engineering\/SKILL.md/);
  assert.match(prompt.ponytail, /level: full/);
  const goals = events.filter(e => e.entry?.customType === "verified-goal").map(e => e.entry.data.goal);
  assert.ok(goals[0].objective.includes(join(dir, "skills/pi-engineering/SKILL.md")));
  assert.equal(goals[0].verify, "./scripts/verify");
  assert.equal(goals[0].audit, false);
  assert.equal(JSON.parse(goals[0].objective.split("\n").at(-1)), objective);
  const results = events.filter(e => e.type === "tool_execution_end" && e.toolName === "goal_complete");
  assert.equal(results.length, 2);
  assert.match(results[0].result.content[0].text, /exited 7/);
  assert.equal(goals.at(-1).status, "complete");
  console.log("Passed model selection, agent permissions, skill discovery and /develop retry.");
} finally {
  rmSync(cwd, { recursive: true, force: true });
}
