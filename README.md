# Umbraco sustainability rules for AI coding agents

This repo gives AI coding agents (Claude Code, GitHub Copilot, Codex and others) rules for building lower-carbon Umbraco websites. A short `AGENTS.md` holds the core rules. Skills hold the detailed guidance and load only when a task needs them. The rules follow the [Umbraco sustainability best practices](https://docs.umbraco.com/sustainability-best-practices) and the [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/).

## What is in this repo

| Path | What it is |
|---|---|
| `AGENTS.md` | Core rules. Always loaded. Under 100 lines. |
| `CLAUDE.md` | One line that imports `AGENTS.md` for Claude Code. |
| `skills/` | Five skills (see below). Each is a folder with a `SKILL.md`. |
| `scripts/` | `install.sh` and `install.ps1` copy the files into a project. |
| `evals/prompts.md` | Sample prompts to check that each skill triggers. |
| `agents/Umbraco-Sustainability.agent.md` | Old file. Now a short pointer to `AGENTS.md`. |

| Skill | Use it for |
|---|---|
| `sustainability-review` | Review a diff or pull request and report findings. |
| `frontend-page-weight` | Images, fonts, scripts, third-party code, caching headers, page weight budget. |
| `backend-efficiency` | Output caching, content queries, Delivery API, background jobs, logging, upgrades. |
| `hosting-and-infrastructure` | Runtime mode, debug mode, hosting, media storage, CDN, idle environments. |
| `editor-content-guidance` | Content types, media, version cleanup, unused content. |

The skills use the open [Agent Skills](https://agentskills.io/specification) format.

## Install

### With the script (recommended)

Clone this repo, then run the script for your system. Replace the target folder with your Umbraco project.

```bash
./scripts/install.sh --target /path/to/your-project --tools claude,codex
```

```powershell
.\scripts\install.ps1 -Target C:\Projects\YourProject -Tools claude,codex
```

`--tools` (or `-Tools`) takes `claude`, `copilot`, `codex`, or a list. The script:

- Copies `AGENTS.md`. If one exists, it asks to append. It never overwrites.
- Copies `CLAUDE.md` for Claude Code. If one exists, it asks to add the line `@AGENTS.md`. Without that line Claude Code does not read `AGENTS.md`.
- Copies the skills into the folder that each tool reads (table below).
- Prints what it did.

Options: `--append` (`-Append`) gives consent to append without asking. `--update-skills` (`-UpdateSkills`) replaces skill folders that already exist.

### By hand

Copy the files yourself.

| Tool | Instructions | Skills folder |
|---|---|---|
| Claude Code | `CLAUDE.md` with `@AGENTS.md`, plus `AGENTS.md` | `.claude/skills/` |
| GitHub Copilot (VS Code and the coding agent) | `AGENTS.md` | `.github/skills/`, `.claude/skills/` or `.agents/skills/` (it reads all three) |
| Codex | `AGENTS.md` | `.agents/skills/` |

Notes, checked against the vendors' documentation:

- **Claude Code** reads `AGENTS.md` itself (version 2.1.277 or later), but only when the project has no `CLAUDE.md`. If the project has one, add the line `@AGENTS.md` to it. Claude Code does not read anything under `.agents/`. See the [Claude Code memory docs](https://code.claude.com/docs/en/memory).
- **GitHub Copilot** reads project skills from `.github/skills/`, `.claude/skills/` and `.agents/skills/`. See [VS Code agent skills](https://code.visualstudio.com/docs/copilot/customization/agent-skills). In VS Code, the local agent reads `AGENTS.md` only when the setting `chat.useAgentsMdFile` is on. `VERIFY:` the default value for your VS Code version.
- **Codex** reads `AGENTS.md` from the repository root down to the working folder. Project skills go in `.agents/skills/`. `VERIFY:` I could not open the official Codex pages (blocked by a web filter). These two points come from third-party summaries. Check them against [the Codex docs](https://developers.openai.com/codex/skills).

Other tools that read `AGENTS.md` or the `SKILL.md` format may also work. They are not tested.

A Claude Code plugin is planned (see "Plugin" below).

## Check that it works

1. Install into a test Umbraco project.
2. Open a new session in your tool.
3. Paste prompts from [evals/prompts.md](evals/prompts.md). Each prompt names the skill that should load and what a good answer looks like.
4. If the wrong skill loads, change the `description` in that skill's `SKILL.md` and try again.

## Contribute a rule or a skill

- Open an issue or a pull request. Keep it small and about one topic.
- Every rule has four parts: what to do, a one-line reason, how to check it, and a link to the matching docs page.
- State which Umbraco versions the rule applies to.
- Take numbers from the docs. Do not invent them. If you cannot find a source, mark the line `VERIFY:` and say what is missing.
- Do not copy introduction or statistics text from the docs. Link to it.
- A skill folder name must match the `name` in its frontmatter. Use lowercase letters, numbers and single hyphens. The `description` is at most 1024 characters. It says what the skill does and when to use it, in the words a developer would type.
- Keep `SKILL.md` short. Put long examples in `references/`.
- Add prompts for your change to `evals/prompts.md`.
- Keep `AGENTS.md` under about 100 lines. Add detail to a skill, not to `AGENTS.md`.

## Package follow-up (not built yet)

The [Umbraco.Community.Sustainability](https://github.com/umbraco-community/Umbraco.Community.Sustainability) package shows page weight and a carbon rating inside the Umbraco backoffice. It works only in the backoffice (a dashboard and a content app), so agents cannot call it. This repo does not change the package.

Idea for separate work: a command-line tool, and possibly an MCP server (a small service that lets agents call outside tools), that runs the same checks.

- Input: one or more URLs.
- Output: page weight, carbon estimate and rating, as readable text and as JSON.
- Exit code: fails when a page goes over the budget, so it can stop a pull request.

When it exists, replace the placeholder in the `Checks` section of `AGENTS.md`. The package roadmap already lists health checks, which could be part of the same work.

## Plugin

A Claude Code plugin and marketplace file are planned as a second step. The plugin will reuse the `skills/` folder in this repo.

## Licence

MIT. See [LICENSE](LICENSE).
