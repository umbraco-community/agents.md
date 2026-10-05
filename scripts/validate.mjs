#!/usr/bin/env node
// Validates the plugins in this repo. No dependencies. Run from anywhere:
//   node scripts/validate.mjs
// Checks:
//   - marketplace.json lists every plugin folder, with the same version as plugin.json
//   - each skill: folder name = frontmatter name, name and description limits
//   - relative links in skills, references and READMEs point to files that exist
//   - AGENTS.md stays under 100 lines
//   - a *-core-rules skill body matches the plugin's AGENTS.md (see sync-core-rules.sh)

import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const problems = [];
const fail = (message) => problems.push(message);
const rel = (path) => path.slice(repo.length + 1).replaceAll('\\', '/');
const read = (path) => readFileSync(path, 'utf8').replaceAll('\r\n', '\n');
const dirs = (path) => (existsSync(path) ? readdirSync(path).filter((n) => statSync(join(path, n)).isDirectory()) : []);

function readJson(path) {
  try {
    return JSON.parse(read(path));
  } catch (error) {
    fail(`${rel(path)}: cannot read JSON (${error.message})`);
    return null;
  }
}

function frontmatter(text) {
  const match = text.match(/^---\n([\s\S]*?)\n---\n/);
  if (!match) return null;
  const fields = {};
  for (const line of match[1].split('\n')) {
    const field = line.match(/^([a-z-]+):\s*(.*)$/);
    if (field) fields[field[1]] = field[2];
  }
  return { fields, body: text.slice(match[0].length) };
}

function markdownFiles(path) {
  const found = [];
  for (const name of readdirSync(path)) {
    const full = join(path, name);
    if (name === 'node_modules' || name.startsWith('.git')) continue;
    if (statSync(full).isDirectory()) found.push(...markdownFiles(full));
    else if (name.endsWith('.md')) found.push(full);
  }
  return found;
}

function checkLinks(file) {
  const text = read(file);
  // Skip fenced code blocks and inline code, which can contain sample links.
  const stripped = text.replace(/```[\s\S]*?```/g, '').replace(/`[^`\n]*`/g, '');
  for (const match of stripped.matchAll(/\]\(([^)\s]+)\)/g)) {
    const target = match[1].split('#')[0];
    if (!target || /^[a-z]+:/i.test(target) || target.startsWith('mailto:')) continue;
    if (!existsSync(resolve(dirname(file), target))) fail(`${rel(file)}: broken link ${match[1]}`);
  }
}

const marketplacePath = join(repo, '.claude-plugin', 'marketplace.json');
const marketplace = existsSync(marketplacePath) ? readJson(marketplacePath) : (fail('.claude-plugin/marketplace.json is missing'), null);
const listed = new Map((marketplace?.plugins ?? []).map((p) => [p.name, p]));

const pluginNames = dirs(join(repo, 'plugins'));
for (const name of pluginNames) {
  const root = join(repo, 'plugins', name);
  const manifest = existsSync(join(root, '.claude-plugin', 'plugin.json')) ? readJson(join(root, '.claude-plugin', 'plugin.json')) : (fail(`plugins/${name}: .claude-plugin/plugin.json is missing`), null);
  if (manifest && manifest.name !== name) fail(`plugins/${name}: plugin.json name is "${manifest.name}", expected "${name}"`);
  if (existsSync(join(root, 'CLAUDE.md'))) fail(`plugins/${name}: CLAUDE.md in a plugin root is not loaded by Claude Code. Use AGENTS.md or a skill`);

  const entry = listed.get(name);
  if (!entry) fail(`marketplace.json does not list plugin "${name}"`);
  else {
    if (entry.source !== `./plugins/${name}`) fail(`marketplace.json: "${name}" source is "${entry.source}", expected "./plugins/${name}"`);
    if (manifest && entry.version !== manifest.version) fail(`"${name}": version is ${manifest.version} in plugin.json but ${entry.version} in marketplace.json`);
  }

  const agentsPath = join(root, 'AGENTS.md');
  const agents = existsSync(agentsPath) ? read(agentsPath) : null;
  if (agents !== null) {
    const lines = agents.trimEnd().split('\n').length;
    if (lines > 100) fail(`plugins/${name}/AGENTS.md has ${lines} lines. The limit is 100`);
  }

  for (const skill of dirs(join(root, 'skills'))) {
    const file = join(root, 'skills', skill, 'SKILL.md');
    if (!existsSync(file)) {
      fail(`${rel(join(root, 'skills', skill))}: SKILL.md is missing`);
      continue;
    }
    const parsed = frontmatter(read(file));
    if (!parsed) {
      fail(`${rel(file)}: frontmatter is missing`);
      continue;
    }
    const { name: skillName, description } = parsed.fields;
    if (skillName !== skill) fail(`${rel(file)}: name "${skillName}" does not match folder "${skill}"`);
    if (!skillName || skillName.length > 64 || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(skillName)) fail(`${rel(file)}: name must be 1-64 characters, lowercase letters, digits and single hyphens`);
    if (!description || description.length > 1024) fail(`${rel(file)}: description must be 1-1024 characters (now ${description?.length ?? 0})`);

    if (skill.endsWith('-core-rules')) {
      if (agents === null) fail(`${rel(file)}: plugin has no AGENTS.md to mirror`);
      else if (parsed.body.replace(/^\n/, '') !== agents) fail(`${rel(file)}: body differs from plugins/${name}/AGENTS.md. Run scripts/sync-core-rules.sh plugins/${name} ${skill}`);
    }
  }

  for (const file of markdownFiles(root)) checkLinks(file);
}

for (const name of listed.keys()) {
  if (!pluginNames.includes(name)) fail(`marketplace.json lists "${name}" but plugins/${name} does not exist`);
}
for (const file of [join(repo, 'README.md'), join(repo, 'AGENTS.md')]) {
  if (existsSync(file)) checkLinks(file);
}

if (problems.length) {
  console.error(`${problems.length} problem(s):`);
  for (const p of problems) console.error(`  - ${p}`);
  process.exit(1);
}
console.log(`OK: ${pluginNames.length} plugin(s) checked.`);
