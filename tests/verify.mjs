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
const { discoverAgents } = await import(`${dir}/npm/node_modules/pi-subagents/src/agents/agents.js`);
const cwd = mkdtempSync(join(tmpdir(), "pi-template-"));
try {
  const { agents } = discoverAgents(cwd, "user", settings.defaultProvider, { projectTrusted: false });
  const role = name => agents.find(a => a.name === name);
  assert.deepEqual([settings.defaultProvider, settings.defaultModel, settings.defaultThinkingLevel],
    ["openai-codex", "gpt-6.3-astra", "high"]);
  assert.equal(role("oracle").model, "openai-codex/gpt-6.3-astra");
  assert.equal(role("oracle").thinking, "max");
  for (const name of ["worker", "poteto-agent"]) {
    const writer = role(name);
    assert.equal(writer.model, "openai-codex/gpt-6.2-sol");
    assert.equal(writer.thinking, "low");
    assert.ok(writer.subagentOnlyExtensions.some(path => path.endsWith("/@dietrichgebert/ponytail")));
  }
  assert.deepEqual(role("comment-sicko").tools, ["read", "grep", "find", "ls", "watchdog_diff"]);
  const models = readFileSync(join(home, ".agents/pstack-models.md"), "utf8").split("\n");
  for (const key of ["feature, refactoring", "bug-fix", "perf-issue", "hillclimb", "swarm workers"]) {
    assert.ok(models.includes(`${key}: ${role("worker").model}:${role("worker").thinking}`), key);
  }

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
