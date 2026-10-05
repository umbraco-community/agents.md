# Contributing to umbraco-community/agents.md

This repo is a catalogue of agent plugins for Umbraco projects. Each plugin is a folder under `plugins/`. These notes are for people (and agents) who change this repo. The rules that a plugin gives to users are inside the plugin, not here.

## Layout

```
.claude-plugin/marketplace.json     lists every plugin (marketplace name: umbraco-community)
plugins/<plugin>/
  .claude-plugin/plugin.json        name must match the folder
  AGENTS.md                         optional. Always-on rules, copied into user projects by the installer
  skills/<skill>/SKILL.md           skills, with references/ for long detail
  agents/<agent>.md                 optional. Subagents
  evals/prompts.md                  sample prompts that check skill triggering
scripts/                            install, sync and validate scripts
```

## Rules for changes

- Keep a change small and about one topic. Use conventional commit messages.
- Run `node scripts/validate.mjs` before you commit. It checks manifests, skill format, links, and that versions match.
- Run `claude plugin validate .` if you have Claude Code. It checks the manifests.
- Do not add a `CLAUDE.md` inside a plugin. Claude Code does not load it from a plugin.
- Do not invent numbers or claims. Take them from official docs. If you cannot find a source, mark the line `VERIFY:` and say what is missing.
- Do not copy introduction or statistics text from docs. Link to it.
- Use plain words. Explain acronyms the first time.

## Add a skill

1. Create `plugins/<plugin>/skills/<name>/SKILL.md`. The folder name must match `name` in the frontmatter. Use lowercase letters, numbers and single hyphens (64 characters at most).
2. Write a `description` of 1024 characters at most. Say what the skill does and when to use it, in the words a developer would type.
3. Write each rule in four parts: what to do, a one-line reason, how to check it, and a link to the docs page. State the Umbraco versions the rule applies to.
4. Keep `SKILL.md` short. Put long examples in `references/`.
5. Add prompts to the plugin's `evals/prompts.md`, including at least one that should not trigger the skill.

## Add a plugin

1. Create `plugins/<name>/` with `.claude-plugin/plugin.json` (`name`, `version`, `description`).
2. Add an entry to `.claude-plugin/marketplace.json`. Use the same name and version.
3. Add the plugin to the table in `README.md`.
4. Start with version `0.1.0`. Use semantic versions. Bump the version in both files when a plugin changes.

## The `*-core-rules` skill

A plugin cannot load an always-on file. So a plugin that has an `AGENTS.md` can also have a skill whose name ends in `-core-rules`. Its body is a copy of `AGENTS.md`.

- Edit `AGENTS.md`, never the skill body.
- Then run `scripts/sync-core-rules.sh plugins/<plugin> <skill-name>`.
- Keep `AGENTS.md` under 100 lines. The validate script checks this.
- The installer skips the `*-core-rules` skill when it copies `AGENTS.md`, so the rules are not loaded twice.
