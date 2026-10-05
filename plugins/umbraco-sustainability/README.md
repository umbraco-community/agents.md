# umbraco-sustainability

Rules and skills that help AI coding agents build lower-carbon Umbraco websites. A short `AGENTS.md` holds the core rules. Skills hold the detailed guidance and load only when a task needs them. The rules follow the [Umbraco sustainability best practices](https://docs.umbraco.com/sustainability-best-practices) and the [W3C Web Sustainability Guidelines](https://w3c.github.io/sustainableweb-wsg/).

## What is in this plugin

| Path | What it is |
|---|---|
| `AGENTS.md` | Core rules. Under 100 lines. For tools that load a rules file. |
| `skills/` | Six skills (below). Each is a folder with a `SKILL.md`. |
| `evals/prompts.md` | Sample prompts to check that each skill triggers. |

| Skill | Use it for |
|---|---|
| `sustainability-core-rules` | The core rules, for tools or setups where `AGENTS.md` is not loaded. Same text as `AGENTS.md`. |
| `sustainability-review` | Review a diff or pull request and report findings. |
| `frontend-page-weight` | Images, fonts, scripts, third-party code, caching headers, page weight budget. |
| `backend-efficiency` | Output caching, content queries, Delivery API, background jobs, logging, upgrades. |
| `hosting-and-infrastructure` | Runtime mode, debug mode, hosting, media storage, CDN, idle environments. |
| `editor-content-guidance` | Content types, media, version cleanup, unused content. |

The skills use the open [Agent Skills](https://agentskills.io/specification) format.

## Install

### Claude Code plugin

```bash
claude plugin marketplace add umbraco-community/agents.md
claude plugin install umbraco-sustainability@umbraco-community
```

Skills appear with the plugin name in front, for example `/umbraco-sustainability:frontend-page-weight`.

A plugin cannot load `AGENTS.md`, so the `sustainability-core-rules` skill carries the core rules instead. It loads when the work matches its description. For rules that are always loaded, use the script below as well.

### Script (all tools)

From a clone of this repo:

```bash
./scripts/install.sh --target /path/to/your-project --tools claude,codex
```

```powershell
.\scripts\install.ps1 -Target C:\Projects\YourProject -Tools claude,codex
```

`--tools` (`-Tools`) takes `claude`, `copilot`, `codex`, or a list. The script:

- Writes `AGENTS.md` between `<!-- umbraco-community:umbraco-sustainability:start -->` and `...:end -->` markers. If an `AGENTS.md` exists, it asks to append. It never overwrites.
- Writes `CLAUDE.md` with the line `@AGENTS.md` for Claude Code. If one exists, it asks to add the line. Without that line Claude Code does not read `AGENTS.md`.
- Copies the skills into the folder that each tool reads (table below). It skips `sustainability-core-rules` when the rules are already in `AGENTS.md`.
- Prints what it did.

Options: `--append` (`-Append`) gives consent to append without asking. `--update-skills` (`-UpdateSkills`) replaces skill folders that already exist.

### By hand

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

## Check that it works

1. Install into a test Umbraco project.
2. Open a new session in your tool.
3. Paste prompts from [evals/prompts.md](evals/prompts.md). Each prompt names the skill that should load and what a good answer looks like.
4. If the wrong skill loads, change the `description` in that skill's `SKILL.md` and try again.

## Package follow-up (not built yet)

The [Umbraco.Community.Sustainability](https://github.com/umbraco-community/Umbraco.Community.Sustainability) package shows page weight and a carbon rating inside the Umbraco backoffice. It works only in the backoffice (a dashboard and a content app), so agents cannot call it. This repo does not change the package.

Idea for separate work: a command-line tool, and possibly an MCP server (a small service that lets agents call outside tools), that runs the same checks.

- Input: one or more URLs.
- Output: page weight, carbon estimate and rating, as readable text and as JSON.
- Exit code: fails when a page goes over the budget, so it can stop a pull request.

When it exists, replace the placeholder in the `Checks` section of `AGENTS.md`, then run `scripts/sync-core-rules.sh plugins/umbraco-sustainability sustainability-core-rules`. The package roadmap already lists health checks, which could be part of the same work.

## Contribute

See the [contributor guide](../../AGENTS.md) at the repo root.
